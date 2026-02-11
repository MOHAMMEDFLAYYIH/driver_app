import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/ride_request_model.dart';
import '../models/trip_model.dart';
import '../services/ride_request_service.dart';
import '../services/navigation_service.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';
import '../controllers/auth_controller.dart';

/// Manages the full ride lifecycle from acceptance to completion.
enum RideState {
  idle,
  accepted,
  navigatingToPickup,
  arrivedAtPickup,
  onTrip,
  navigatingToDropoff,
  completed,
}

class RideController extends GetxController {
  final RideRequestService _rideService = Get.find<RideRequestService>();
  final NavigationService _navService = Get.find<NavigationService>();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final LocationService _locationService = Get.find<LocationService>();

  // ==================== OBSERVABLES ====================

  /// Current ride state
  final Rx<RideState> rideState = RideState.idle.obs;

  /// Current ride request being processed
  final Rx<RideRequestModel?> currentRide = Rx<RideRequestModel?>(null);

  /// Route polyline points (for map overlay)
  final RxList<LatLng> routePoints = <LatLng>[].obs;

  /// Markers for pickup/dropoff
  final RxSet<Marker> rideMarkers = <Marker>{}.obs;

  /// Polylines for map
  final RxSet<Polyline> ridePolylines = <Polyline>{}.obs;

  /// ETA in minutes
  final RxInt eta = 0.obs;

  /// Distance remaining in km
  final RxDouble distanceRemaining = 0.0.obs;

  /// Ride start time for duration tracking
  DateTime? _rideStartTime;

  /// GPS stream subscription for active ride
  StreamSubscription<Position>? _rideLocationStream;

  // ==================== RIDE LIFECYCLE ====================

  /// Accept a ride request
  Future<void> acceptRide(RideRequestModel request) async {
    final driverId = Get.find<AuthController>().driverId;

    final success = await _rideService.acceptRide(request.id, driverId);
    if (!success) {
      Get.snackbar('Error', 'Failed to accept ride',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    currentRide.value = request;
    rideState.value = RideState.accepted;

    // Get route to pickup
    await _navigateToPickup();
  }

  /// Reject a ride request
  Future<void> rejectRide(RideRequestModel request) async {
    final driverId = Get.find<AuthController>().driverId;
    await _rideService.rejectRide(request.id, driverId);
  }

  /// Navigate to pickup location
  Future<void> _navigateToPickup() async {
    rideState.value = RideState.navigatingToPickup;

    final currentPos = _locationService.currentPosition.value;
    if (currentPos == null || currentRide.value == null) return;

    final ride = currentRide.value!;
    final origin = LatLng(currentPos.latitude, currentPos.longitude);
    final destination = LatLng(ride.pickupLat, ride.pickupLng);

    // Fetch route
    final points = await _navService.getRoutePolyline(
      origin: origin,
      destination: destination,
    );

    routePoints.value = points;
    _updateRoutePolyline(points, Colors.blue);
    _setPickupMarker(ride);
    _calculateDistanceAndETA(origin, destination);

    // Start navigation GPS tracking
    _startRideLocationTracking();

    // Navigate to active ride screen
    Get.toNamed('/active-ride');
  }

  /// Mark as arrived at pickup
  Future<void> markArrivedAtPickup() async {
    if (currentRide.value == null) return;

    await _rideService.markArrived(currentRide.value!.id);
    rideState.value = RideState.arrivedAtPickup;

    Get.snackbar(
      'Arrived!',
      'Waiting for passenger...',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }

  /// Start the trip (passenger picked up)
  Future<void> startTrip() async {
    if (currentRide.value == null) return;

    await _rideService.startTrip(currentRide.value!.id);
    rideState.value = RideState.onTrip;
    _rideStartTime = DateTime.now();

    // Re-route to dropoff
    await _navigateToDropoff();
  }

  /// Navigate to dropoff location
  Future<void> _navigateToDropoff() async {
    rideState.value = RideState.navigatingToDropoff;

    final currentPos = _locationService.currentPosition.value;
    if (currentPos == null || currentRide.value == null) return;

    final ride = currentRide.value!;
    final origin = LatLng(currentPos.latitude, currentPos.longitude);
    final destination = LatLng(ride.dropoffLat, ride.dropoffLng);

    // Fetch route to dropoff
    final points = await _navService.getRoutePolyline(
      origin: origin,
      destination: destination,
    );

    routePoints.value = points;
    _updateRoutePolyline(points, Colors.green);
    _setDropoffMarker(ride);
    _calculateDistanceAndETA(origin, destination);
  }

  /// Complete the trip
  Future<void> completeTrip() async {
    if (currentRide.value == null) return;

    final ride = currentRide.value!;
    final driverId = Get.find<AuthController>().driverId;

    // Calculate final trip data
    final endTime = DateTime.now();
    final duration = _rideStartTime != null
        ? endTime.difference(_rideStartTime!).inMinutes
        : ride.estimatedDuration;

    // Complete in RTDB
    await _rideService.completeTrip(ride.id, fare: ride.estimatedFare);

    // Save trip record to Firestore
    final trip = TripModel(
      id: ride.id,
      rideRequestId: ride.id,
      driverId: driverId,
      userId: ride.userId,
      userName: ride.userName,
      pickupAddress: ride.pickupAddress,
      dropoffAddress: ride.dropoffAddress,
      pickupLat: ride.pickupLat,
      pickupLng: ride.pickupLng,
      dropoffLat: ride.dropoffLat,
      dropoffLng: ride.dropoffLng,
      fare: ride.estimatedFare,
      distance: ride.estimatedDistance,
      duration: duration,
      status: TripStatus.completed,
      startTime: _rideStartTime ?? DateTime.now(),
      endTime: endTime,
    );
    await _firebaseService.saveTripRecord(trip);

    // Reset state
    _resetRide();

    Get.snackbar(
      'Trip Completed!',
      'Fare: \$${ride.estimatedFare.toStringAsFixed(2)}',
      backgroundColor: const Color(0xFF00C853),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );

    // Go back to home
    Get.offAllNamed('/home');
  }

  /// Cancel the current ride
  Future<void> cancelRide() async {
    if (currentRide.value != null) {
      final driverId = Get.find<AuthController>().driverId;
      await _rideService.rejectRide(currentRide.value!.id, driverId);
    }
    _resetRide();
    Get.offAllNamed('/home');
  }

  /// Open external navigation (Google Maps)
  void openExternalNavigation() {
    if (currentRide.value == null) return;
    final ride = currentRide.value!;

    if (rideState.value == RideState.navigatingToPickup ||
        rideState.value == RideState.accepted) {
      _navService.launchGoogleMapsNavigation(
        destLat: ride.pickupLat,
        destLng: ride.pickupLng,
      );
    } else {
      _navService.launchGoogleMapsNavigation(
        destLat: ride.dropoffLat,
        destLng: ride.dropoffLng,
      );
    }
  }

  // ==================== HELPERS ====================

  void _startRideLocationTracking() {
    _rideLocationStream?.cancel();
    _rideLocationStream =
        _locationService.getNavigationStream().listen((Position position) {
      // Update distance and ETA in real-time
      if (currentRide.value != null) {
        final ride = currentRide.value!;
        final destLat = rideState.value == RideState.navigatingToDropoff
            ? ride.dropoffLat
            : ride.pickupLat;
        final destLng = rideState.value == RideState.navigatingToDropoff
            ? ride.dropoffLng
            : ride.pickupLng;

        distanceRemaining.value = _locationService.calculateDistance(
          position.latitude,
          position.longitude,
          destLat,
          destLng,
        );
        eta.value = _navService.estimateETA(distanceRemaining.value);
      }
    });
  }

  void _updateRoutePolyline(List<LatLng> points, Color color) {
    ridePolylines.clear();
    if (points.isNotEmpty) {
      ridePolylines.add(Polyline(
        polylineId: const PolylineId('ride_route'),
        points: points,
        color: color,
        width: 5,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ));
    }
  }

  void _setPickupMarker(RideRequestModel ride) {
    rideMarkers.clear();
    rideMarkers.add(Marker(
      markerId: const MarkerId('pickup'),
      position: LatLng(ride.pickupLat, ride.pickupLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(
        title: 'Pickup',
        snippet: ride.pickupAddress,
      ),
    ));
  }

  void _setDropoffMarker(RideRequestModel ride) {
    rideMarkers.add(Marker(
      markerId: const MarkerId('dropoff'),
      position: LatLng(ride.dropoffLat, ride.dropoffLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(
        title: 'Drop-off',
        snippet: ride.dropoffAddress,
      ),
    ));
  }

  void _calculateDistanceAndETA(LatLng origin, LatLng destination) {
    distanceRemaining.value = _locationService.calculateDistance(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );
    eta.value = _navService.estimateETA(distanceRemaining.value);
  }

  void _resetRide() {
    _rideLocationStream?.cancel();
    _rideLocationStream = null;
    currentRide.value = null;
    rideState.value = RideState.idle;
    routePoints.clear();
    rideMarkers.clear();
    ridePolylines.clear();
    eta.value = 0;
    distanceRemaining.value = 0.0;
    _rideStartTime = null;
  }

  @override
  void onClose() {
    _rideLocationStream?.cancel();
    super.onClose();
  }
}
