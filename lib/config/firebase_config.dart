/// Firebase collection/node path constants for the Driver App.
class FirebaseConfig {
  FirebaseConfig._();

  // Firestore Collections
  static const String driversCollection = 'drivers';
  static const String tripsCollection = 'trips';
  static const String earningsCollection = 'earnings';

  // Realtime Database Nodes
  static const String rideRequestsNode = 'ride_requests';
  static const String driverLocationNode = 'driver_locations';
  static const String activeRidesNode = 'active_rides';

  // Sub-fields
  static const String locationField = 'location';
  static const String statusField = 'status';
  static const String isOnlineField = 'isOnline';
  static const String lastUpdatedField = 'lastUpdated';
}
