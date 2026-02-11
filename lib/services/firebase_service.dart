import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../config/firebase_config.dart';
import '../models/driver_model.dart';
import '../models/trip_model.dart';

/// Centralized Firebase helper for Firestore read/write operations.
class FirebaseService extends GetxService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // ==================== DRIVER OPERATIONS ====================

  /// Get driver profile from Firestore
  Future<DriverModel?> getDriverProfile(String driverId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.driversCollection)
          .doc(driverId)
          .get();

      if (doc.exists && doc.data() != null) {
        return DriverModel.fromJson(doc.data()!, docId: doc.id);
      }
      return null;
    } catch (e) {
      print('FirebaseService: Error getting driver profile: $e');
      return null;
    }
  }

  /// Create or update driver profile
  Future<void> saveDriverProfile(DriverModel driver) async {
    try {
      await _firestore
          .collection(FirebaseConfig.driversCollection)
          .doc(driver.id)
          .set(driver.toJson(), SetOptions(merge: true));
    } catch (e) {
      print('FirebaseService: Error saving driver profile: $e');
    }
  }

  /// Update driver online/offline status
  Future<void> updateDriverStatus(String driverId, bool isOnline) async {
    try {
      await _firestore
          .collection(FirebaseConfig.driversCollection)
          .doc(driverId)
          .update({
        FirebaseConfig.isOnlineField: isOnline,
        FirebaseConfig.lastUpdatedField: FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('FirebaseService: Error updating driver status: $e');
    }
  }

  /// Update driver location in Firestore
  Future<void> updateDriverLocation(
      String driverId, double lat, double lng) async {
    try {
      await _firestore
          .collection(FirebaseConfig.driversCollection)
          .doc(driverId)
          .update({
        'latitude': lat,
        'longitude': lng,
        FirebaseConfig.lastUpdatedField: FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('FirebaseService: Error updating driver location: $e');
    }
  }

  // ==================== TRIP OPERATIONS ====================

  /// Save a completed trip record
  Future<void> saveTripRecord(TripModel trip) async {
    try {
      await _firestore
          .collection(FirebaseConfig.tripsCollection)
          .doc(trip.id)
          .set(trip.toJson());
    } catch (e) {
      print('FirebaseService: Error saving trip record: $e');
    }
  }

  /// Fetch trips for a driver within a date range
  Future<List<TripModel>> fetchTrips({
    required String driverId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseConfig.tripsCollection)
          .where('driverId', isEqualTo: driverId)
          .where('startTime',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('startTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => TripModel.fromJson(doc.data(), docId: doc.id))
          .toList();
    } catch (e) {
      print('FirebaseService: Error fetching trips: $e');
      return [];
    }
  }

  /// Fetch today's trips for a driver
  Future<List<TripModel>> fetchTodayTrips(String driverId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return fetchTrips(
      driverId: driverId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  /// Fetch this week's trips for a driver
  Future<List<TripModel>> fetchWeekTrips(String driverId) async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startDate =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endDate = startDate.add(const Duration(days: 7));

    return fetchTrips(
      driverId: driverId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
