import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';

/// Service to fetch polyline routes and launch external navigation apps.
class NavigationService extends GetxService {
  // final PolylinePoints _polylinePoints = PolylinePoints();

  // Replace with your actual Google Maps API key
  static const String _apiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  /// Fetch route polyline between origin and destination
  Future<List<LatLng>> getRoutePolyline({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final polylinePoints = PolylinePoints(apiKey: _apiKey);
      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        request: PolylineRequest(
          origin: PointLatLng(origin.latitude, origin.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          mode: TravelMode.driving,
        ),
      );

      if (result.points.isNotEmpty) {
        return result.points
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();
      }
      return [];
    } catch (e) {
      print('NavigationService: Error fetching route: $e');
      return [];
    }
  }

  /// Launch Google Maps for turn-by-turn navigation
  Future<void> launchGoogleMapsNavigation({
    required double destLat,
    required double destLng,
  }) async {
    final url = Uri.parse(
      'google.navigation:q=$destLat,$destLng&mode=d',
    );
    final webUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng&travelmode=driving',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Could not launch navigation');
    }
  }

  /// Launch Waze navigation
  Future<void> launchWazeNavigation({
    required double destLat,
    required double destLng,
  }) async {
    final url = Uri.parse(
      'https://waze.com/ul?ll=$destLat,$destLng&navigate=yes',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Waze is not installed');
    }
  }

  /// Calculate estimated time of arrival in minutes based on distance
  int estimateETA(double distanceKm, {double avgSpeedKmh = 40.0}) {
    if (distanceKm <= 0) return 0;
    return ((distanceKm / avgSpeedKmh) * 60).round();
  }
}
