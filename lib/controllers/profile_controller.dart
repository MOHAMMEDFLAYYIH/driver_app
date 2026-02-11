import 'package:get/get.dart';
import '../models/driver_model.dart';
import '../models/driver_stats_model.dart';
import '../services/firebase_service.dart';
import '../controllers/auth_controller.dart';

/// Controller for managing the driver's profile and vehicle information.
class ProfileController extends GetxController {
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // ==================== OBSERVABLES ====================

  final Rx<DriverModel?> driver = Rx<DriverModel?>(null);
  final Rx<DriverStatsModel?> stats = Rx<DriverStatsModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // ==================== LIFECYCLE ====================

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    fetchDriverStats();
  }

  // ==================== ACTIONS ====================

  Future<void> fetchDriverStats() async {
    isLoading.value = true;
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Dummy data
      stats.value = DriverStatsModel(
        driverName: driver.value?.name ?? 'Mohammed Ihsan',
        profileImageUrl: driver.value?.profileImageUrl ?? 'https://i.pravatar.cc/300',
        rating: 4.8,
        totalCompletedTrips: 1250,
        totalCancelledTrips: 12,
        totalKilometers: 3500.5,
        totalOnlineHours: 120.5,
      );
    } catch (e) {
      print('ProfileController: Error fetching stats: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProfile() async {
    // isLoading.value = true; // conflicting with fetchDriverStats loading state for now
    try {
      final driverId = Get.find<AuthController>().driverId;
      if (driverId.isEmpty) return;

      final profile = await _firebaseService.getDriverProfile(driverId);
      driver.value = profile;
      
      // Update stats name if available
      if (stats.value != null && profile != null) {
         stats.value = DriverStatsModel(
            driverName: profile.name,
            profileImageUrl: profile.profileImageUrl,
            rating: stats.value!.rating,
            totalCompletedTrips: stats.value!.totalCompletedTrips,
            totalCancelledTrips: stats.value!.totalCancelledTrips,
            totalKilometers: stats.value!.totalKilometers,
            totalOnlineHours: stats.value!.totalOnlineHours,
         );
      }

    } catch (e) {
      print('ProfileController: Error loading profile: $e');
    } finally {
      // isLoading.value = false;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? profileImageUrl,
    VehicleInfo? vehicle,
  }) async {
    if (driver.value == null) return;

    isSaving.value = true;
    try {
      final updated = driver.value!.copyWith(
        name: name,
        email: email,
        profileImageUrl: profileImageUrl,
        vehicle: vehicle,
      );
      await _firebaseService.saveDriverProfile(updated);
      driver.value = updated;

      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile');
    } finally {
      isSaving.value = false;
    }
  }
}
