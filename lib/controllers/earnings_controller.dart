import 'package:get/get.dart';
import '../models/earnings_model.dart';
import '../models/trip_model.dart';
import '../services/firebase_service.dart';
import '../controllers/auth_controller.dart';

/// Controller for fetching and displaying driver earnings.
class EarningsController extends GetxController {
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // ==================== OBSERVABLES ====================

  /// Current selected tab: 0=Today, 1=This Week, 2=This Month
  final RxInt selectedTab = 0.obs;

  /// Loading state
  final RxBool isLoading = false.obs;

  /// Earnings data for each tab
  final Rx<EarningsModel> todayEarnings = EarningsModel(
    date: DateTime.now(),
  ).obs;

  final Rx<EarningsModel> weekEarnings = EarningsModel(
    date: DateTime.now(),
  ).obs;

  final Rx<EarningsModel> monthEarnings = EarningsModel(
    date: DateTime.now(),
  ).obs;

  /// Current displayed earnings based on selected tab
  EarningsModel get currentEarnings {
    switch (selectedTab.value) {
      case 1:
        return weekEarnings.value;
      case 2:
        return monthEarnings.value;
      default:
        return todayEarnings.value;
    }
  }

  /// List of trips for the selected tab
  final RxList<TripModel> displayedTrips = <TripModel>[].obs;

  // ==================== LIFECYCLE ====================

  @override
  void onInit() {
    super.onInit();
    fetchAllEarnings();
  }

  // ==================== ACTIONS ====================

  void changeTab(int index) {
    selectedTab.value = index;
    _updateDisplayedTrips();
  }

  Future<void> fetchAllEarnings() async {
    isLoading.value = true;
    final driverId = Get.find<AuthController>().driverId;
    if (driverId.isEmpty) {
      isLoading.value = false;
      return;
    }

    try {
      // Fetch today's trips
      final todayTrips = await _firebaseService.fetchTodayTrips(driverId);
      todayEarnings.value =
          EarningsModel.fromTrips(DateTime.now(), todayTrips);

      // Fetch this week's trips
      final weekTrips = await _firebaseService.fetchWeekTrips(driverId);
      weekEarnings.value =
          EarningsModel.fromTrips(DateTime.now(), weekTrips);

      // Fetch this month's trips
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      final monthTrips = await _firebaseService.fetchTrips(
        driverId: driverId,
        startDate: startOfMonth,
        endDate: endOfMonth,
      );
      monthEarnings.value =
          EarningsModel.fromTrips(DateTime.now(), monthTrips);

      _updateDisplayedTrips();
    } catch (e) {
      print('EarningsController: Error fetching earnings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateDisplayedTrips() {
    switch (selectedTab.value) {
      case 1:
        displayedTrips.value = weekEarnings.value.trips;
        break;
      case 2:
        displayedTrips.value = monthEarnings.value.trips;
        break;
      default:
        displayedTrips.value = todayEarnings.value.trips;
    }
  }
}
