import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../config/app_colors.dart';
import '../../models/trip_model.dart';
import '../../services/firebase_service.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/trip_tile.dart';

/// Past trips history screen with a scrollable list.
class TripsHistoryScreen extends StatelessWidget {
  const TripsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Get.find<FirebaseService>();
    final driverId = Get.find<AuthController>().driverId;
    final trips = <TripModel>[].obs;
    final isLoading = true.obs;

    // Load trips
    Future<void> loadTrips() async {
      isLoading.value = true;
      try {
        final now = DateTime.now();
        final thirtyDaysAgo = now.subtract(const Duration(days: 30));
        trips.value = await firebaseService.fetchTrips(
          driverId: driverId,
          startDate: thirtyDaysAgo,
          endDate: now,
        );
      } catch (e) {
        print('TripsHistoryScreen: Error loading trips: $e');
      } finally {
        isLoading.value = false;
      }
    }

    loadTrips();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Trip History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (trips.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.directions_car_outlined,
                    size: 80, color: AppColors.textHint),
                const SizedBox(height: 16),
                const Text(
                  'No trips yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your completed trips will appear here',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          );
        }

        // Group trips by date
        final groupedTrips = <String, List<TripModel>>{};
        final dateFormat = DateFormat('EEEE, MMM d');
        for (final trip in trips) {
          final key = dateFormat.format(trip.startTime);
          groupedTrips.putIfAbsent(key, () => []).add(trip);
        }

        return RefreshIndicator(
          onRefresh: loadTrips,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupedTrips.length,
            itemBuilder: (context, index) {
              final date = groupedTrips.keys.elementAt(index);
              final dayTrips = groupedTrips[date]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index > 0) const SizedBox(height: 16),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...dayTrips.map(
                    (trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TripTile(trip: trip),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }
}
