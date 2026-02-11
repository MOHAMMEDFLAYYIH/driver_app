import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/navigation_service.dart';

/// Controller for managing route polylines and navigation state.
class NavigationController extends GetxController {
  final NavigationService _navService = Get.find<NavigationService>();

  // ==================== OBSERVABLES ====================

  /// Route polyline coordinates
  final RxList<LatLng> routeCoordinates = <LatLng>[].obs;

  /// Whether a route is being calculated
  final RxBool isCalculating = false.obs;

  /// Current ETA in minutes
  final RxInt currentETA = 0.obs;

  /// Current remaining distance in km
  final RxDouble remainingDistance = 0.0.obs;

  /// Navigation active flag
  final RxBool isNavigating = false.obs;

  // ==================== ACTIONS ====================

  /// Calculate a route between two points
  Future<List<LatLng>> calculateRoute(LatLng origin, LatLng destination) async {
    isCalculating.value = true;
    try {
      final points = await _navService.getRoutePolyline(
        origin: origin,
        destination: destination,
      );
      routeCoordinates.value = points;
      currentETA.value = _navService.estimateETA(remainingDistance.value);
      isNavigating.value = points.isNotEmpty;
      return points;
    } catch (e) {
      print('NavigationController: Error calculating route: $e');
      return [];
    } finally {
      isCalculating.value = false;
    }
  }

  /// Update remaining distance and ETA
  void updateProgress(double distanceKm) {
    remainingDistance.value = distanceKm;
    currentETA.value = _navService.estimateETA(distanceKm);
  }

  /// Launch external Google Maps navigation
  void launchExternalNav(double lat, double lng) {
    _navService.launchGoogleMapsNavigation(destLat: lat, destLng: lng);
  }

  /// Launch Waze navigation
  void launchWaze(double lat, double lng) {
    _navService.launchWazeNavigation(destLat: lat, destLng: lng);
  }

  /// Stop navigation and clear route
  void stopNavigation() {
    routeCoordinates.clear();
    isNavigating.value = false;
    currentETA.value = 0;
    remainingDistance.value = 0.0;
  }
}
