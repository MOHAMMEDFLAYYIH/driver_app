import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/ride_request_service.dart';
import '../services/firebase_service.dart';
import '../services/background_service.dart';
import '../controllers/auth_controller.dart';
import '../models/ride_request_model.dart';

/// Main home screen controller: Google Map, online/offline toggle,
/// ride request listening, and today's stats.
class HomeController extends GetxController {
  final LocationService _locationService = Get.find<LocationService>();
  final RideRequestService _rideRequestService = Get.find<RideRequestService>();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // ==================== OBSERVABLES ====================

  /// Online/Offline toggle
  final RxBool isOnline = false.obs;

  /// Map loading indicator
  final RxBool isMapLoading = true.obs;

  /// Markers on the map
  final RxSet<Marker> markers = <Marker>{}.obs;

  /// Polylines on the map (for route display)
  final RxSet<Polyline> polylines = <Polyline>{}.obs;

  /// Google Map controller
  final Completer<GoogleMapController> mapController = Completer();

  /// Current GPS position
  final Rx<Position?> currentPosition = Rx<Position?>(null);

  /// Incoming ride request (triggers popup)
  final Rx<RideRequestModel?> incomingRequest = Rx<RideRequestModel?>(null);

  /// Today's stats
  final RxDouble todayEarnings = 0.0.obs;
  final RxInt todayTrips = 0.obs;

  // ==================== PRIVATE ====================

  StreamSubscription<Position>? _positionStream;
  StreamSubscription<Map<String, dynamic>?>? _bgLocationStream;
  Worker? _requestWorker;

  // ==================== LIFECYCLE ====================

  @override
  void onInit() {
    super.onInit();
    _initializeMap();
    _watchRideRequests();
    _loadTodayStats();
  }

  Future<void> _initializeMap() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        currentPosition.value = position;
        _updateDriverMarker(position);
        _animateToPosition(position);
      }
    } catch (e) {
      Get.snackbar('Location Error', 'Failed to get location: $e',
          backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } finally {
      isMapLoading.value = false;
    }
  }

  /// Watch the ride request service for incoming requests
  void _watchRideRequests() {
    _requestWorker = ever(
      _rideRequestService.incomingRequest,
      (RideRequestModel? request) {
        if (request != null && isOnline.value) {
          incomingRequest.value = request;
        }
      },
    );
  }

  /// Load today's earnings and trip count
  Future<void> _loadTodayStats() async {
    try {
      final authController = Get.find<AuthController>();
      if (authController.driverId.isEmpty) return;

      final trips =
          await _firebaseService.fetchTodayTrips(authController.driverId);
      todayTrips.value = trips.length;
      todayEarnings.value = trips.fold(0.0, (sum, trip) => sum + trip.fare);
    } catch (e) {
      print('HomeController: Error loading today stats: $e');
    }
  }

  // ==================== ONLINE/OFFLINE TOGGLE ====================

  void toggleOnlineStatus() {
    isOnline.value = !isOnline.value;

    if (isOnline.value) {
      _goOnline();
    } else {
      _goOffline();
    }
  }

  void _goOnline() {
    // Start foreground GPS stream
    _positionStream = _locationService.getPositionStream().listen(
      (Position position) {
        currentPosition.value = position;
        _updateDriverMarker(position);
        _animateToPosition(position);
        _syncLocationToFirebase(position);
      },
    );

    // Start background location service
    BackgroundLocationService.startService();
    _bgLocationStream = BackgroundLocationService.locationUpdates.listen(
      (data) {
        if (data != null) {
          final lat = data['latitude'] as double;
          final lng = data['longitude'] as double;
          _syncLocationToFirebase(
            null,
            overrideLat: lat,
            overrideLng: lng,
          );
        }
      },
    );

    // Start listening for ride requests
    final driverId = Get.find<AuthController>().driverId;
    _rideRequestService.startListening(driverId);

    // Update status in Firebase
    _firebaseService.updateDriverStatus(driverId, true);

    Get.snackbar(
      'You\'re Online!',
      'You will now receive ride requests',
      backgroundColor: const Color(0xFF00C853),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

  void _goOffline() {
    // Stop GPS stream
    _positionStream?.cancel();
    _positionStream = null;

    // Stop background service
    BackgroundLocationService.stopService();
    _bgLocationStream?.cancel();
    _bgLocationStream = null;

    // Stop listening for ride requests
    _rideRequestService.stopListening();
    incomingRequest.value = null;

    // Update status in Firebase
    final driverId = Get.find<AuthController>().driverId;
    _firebaseService.updateDriverStatus(driverId, false);

    Get.snackbar(
      'You\'re Offline',
      'You will not receive ride requests',
      backgroundColor: Colors.grey[700],
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

  // ==================== MAP HELPERS ====================

  void _updateDriverMarker(Position position) {
    markers.clear();
    markers.add(
      Marker(
        markerId: const MarkerId('driver_location'),
        position: LatLng(position.latitude, position.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Your Location'),
        anchor: const Offset(0.5, 0.5),
      ),
    );
  }

  void _animateToPosition(Position position) async {
    if (!mapController.isCompleted) return;
    final controller = await mapController.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 16.0,
        ),
      ),
    );
  }

  void _syncLocationToFirebase(Position? position,
      {double? overrideLat, double? overrideLng}) {
    final driverId = Get.find<AuthController>().driverId;
    if (driverId.isEmpty) return;

    final lat = overrideLat ?? position?.latitude ?? 0;
    final lng = overrideLng ?? position?.longitude ?? 0;

    _firebaseService.updateDriverLocation(driverId, lat, lng);
  }

  /// Re-center map on driver's current position
  void recenterMap() {
    if (currentPosition.value != null) {
      _animateToPosition(currentPosition.value!);
    }
  }

  /// Refresh today's stats
  void refreshStats() => _loadTodayStats();

  /// Clear the incoming request (after accept/reject)
  void clearIncomingRequest() {
    incomingRequest.value = null;
  }

  // ==================== CLEANUP ====================

  @override
  void onClose() {
    _positionStream?.cancel();
    _bgLocationStream?.cancel();
    _requestWorker?.dispose();
    super.onClose();
  }
}
