import 'dart:async';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/firebase_service.dart';
import '../services/ride_request_service.dart';
import '../models/driver_model.dart';
import '../models/trip_model.dart';
import '../models/ride_request_model.dart';
import 'mock_data.dart';

/// Mock implementation of LocationService
class MockLocationService extends LocationService {
  @override
  Future<bool> checkPermissions() async => true;

  @override
  Future<Position?> getCurrentLocation() async {
    // Return a fixed mock position (Baghdad)
    return Position(
      latitude: MockData.driverProfile.latitude,
      longitude: MockData.driverProfile.longitude,
      timestamp: DateTime.now(),
      accuracy: 10,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0, // Added to fix potential missing argument if new geolocator version
      headingAccuracy: 0, // Added to fix potential missing argument
    );
  }

  @override
  Stream<Position> getPositionStream({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 10,
  }) {
    // Return a stream that emits the same location every 3 seconds
    return Stream.periodic(const Duration(seconds: 3), (_) {
      return Position(
        latitude: MockData.driverProfile.latitude,
        longitude: MockData.driverProfile.longitude,
        timestamp: DateTime.now(),
        accuracy: 10,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    });
  }
}

/// Mock implementation of FirebaseService
class MockFirebaseService extends FirebaseService {
  @override
  Future<DriverModel?> getDriverProfile(String driverId) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    return MockData.driverProfile;
  }

  @override
  Future<void> saveDriverProfile(DriverModel driver) async {
    print('MockFirebaseService: Saved driver profile ${driver.toJson()}');
  }

  @override
  Future<void> updateDriverStatus(String driverId, bool isOnline) async {
    print('MockFirebaseService: Driver $driverId is now ${isOnline ? 'Online' : 'Offline'}');
  }

  @override
  Future<void> updateDriverLocation(String driverId, double lat, double lng) async {
    // No-op
  }
  
  @override
  Future<List<TripModel>> fetchTodayTrips(String driverId) async {
     return [];
  }
  
  @override
  Future<List<TripModel>> fetchWeekTrips(String driverId) async {
     return [];
  }
}

/// Mock implementation of RideRequestService
class MockRideRequestService extends RideRequestService {
  Timer? _simulationTimer;

  @override
  void startListening(String driverId) {
    print('MockRideRequestService: Started listening for rides...');
    isListening.value = true;
    
    // Simulate an incoming ride after 5 seconds
    _simulationTimer?.cancel();
    _simulationTimer = Timer(const Duration(seconds: 5), () {
      print('MockRideRequestService: Incoming ride!');
      incomingRequest.value = MockData.incomingRequest;
    });
  }

  @override
  void stopListening() {
    print('MockRideRequestService: Stopped listening.');
    isListening.value = false;
    _simulationTimer?.cancel();
    incomingRequest.value = null;
  }

  @override
  Future<bool> acceptRide(String requestId, String driverId) async {
    print('MockRideRequestService: Ride accepted');
    incomingRequest.value = null; 
    // In a real app, we might move this to a "current trip" state, 
    // but the controller handles the UI state usually.
    return true;
  }

  @override
  Future<bool> rejectRide(String requestId, String driverId) async {
    print('MockRideRequestService: Ride rejected');
    incomingRequest.value = null;
    return true;
  }
  
  @override
  Future<void> markArrived(String requestId) async {
    print('MockRideRequestService: Driver arrived');
  }

  @override
  Future<void> startTrip(String requestId) async {
    print('MockRideRequestService: Trip started');
  }

  @override
  Future<void> completeTrip(String requestId, {double? fare}) async {
    print('MockRideRequestService: Trip completed. Fare: $fare');
  }
}
