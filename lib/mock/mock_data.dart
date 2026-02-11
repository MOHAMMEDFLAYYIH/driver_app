import '../models/driver_model.dart';
import '../models/ride_request_model.dart';

class MockData {
  static const String driverId = 'test_driver_123';
  
  static final DriverModel driverProfile = DriverModel(
    id: driverId,
    name: 'Captain Test',
    phone: '+9647500000000',
    email: 'captain@test.com',
    profileImageUrl: 'https://i.pravatar.cc/300', // Random avatar
    vehicle: VehicleInfo(
      plateNumber: 'Baghdad 12345',
      model: 'Toyota Camry',
      color: 'White',
      year: '2022',
    ),
    isOnline: true,
    rating: 4.8,
    totalTrips: 150,
    latitude: 33.3152, // Baghdad
    longitude: 44.3661,
  );

  static final RideRequestModel incomingRequest = RideRequestModel(
    id: 'ride_req_999',
    userId: 'user_456',
    userName: 'Ahmed Ali',
    userPhone: '+9647700000000',
    pickupAddress: 'Baghdad Mall',
    dropoffAddress: 'Al-Mansour',
    pickupLat: 33.3100,
    pickupLng: 44.3600,
    dropoffLat: 33.3200,
    dropoffLng: 44.3700,
    estimatedFare: 5000,
    estimatedDistance: 3.5,
    estimatedDuration: 15,
    timestamp: DateTime.now(),
  );
}
