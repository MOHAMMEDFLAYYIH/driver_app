import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../controllers/ride_controller.dart';
import '../../controllers/home_controller.dart';
import '../../config/app_colors.dart';
import 'dart:async';

/// Active ride screen with map, polyline route, passenger info,
/// and action buttons (Arrived / Start Trip / Complete Trip).
class ActiveRideScreen extends StatelessWidget {
  const ActiveRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rideCtrl = Get.find<RideController>();
    final homeCtrl = Get.find<HomeController>();
    final Completer<GoogleMapController> mapController = Completer();

    return Scaffold(
      body: Stack(
        children: [
          // ==================== MAP ====================
          Obx(() => GoogleMap(
                mapType: MapType.normal,
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    homeCtrl.currentPosition.value?.latitude ?? 33.3152,
                    homeCtrl.currentPosition.value?.longitude ?? 44.3661,
                  ),
                  zoom: 14.0,
                ),
                onMapCreated: (controller) {
                  if (!mapController.isCompleted) {
                    mapController.complete(controller);
                  }
                },
                markers: {
                  ...homeCtrl.markers,
                  ...rideCtrl.rideMarkers,
                },
                polylines: rideCtrl.ridePolylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
              )),

          // ==================== BACK BUTTON ====================
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: GestureDetector(
              onTap: () => _showCancelDialog(context, rideCtrl),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child:
                    const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
              ),
            ),
          ),

          // ==================== ETA/DISTANCE CHIP ====================
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: Obx(() => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '${rideCtrl.eta.value} min',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.straighten, color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${rideCtrl.distanceRemaining.value.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )),
          ),

          // ==================== BOTTOM SHEET ====================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Obx(() => _buildBottomSheet(context, rideCtrl)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet(BuildContext context, RideController rideCtrl) {
    final ride = rideCtrl.currentRide.value;
    if (ride == null) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 20),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Ride state label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _stateColor(rideCtrl.rideState.value).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _stateLabel(rideCtrl.rideState.value),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _stateColor(rideCtrl.rideState.value),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Passenger info
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.accent.withOpacity(0.1),
                child: const Icon(Icons.person, color: AppColors.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ride.userName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (ride.userPhone.isNotEmpty)
                      Text(
                        ride.userPhone,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              // External navigation button
              GestureDetector(
                onTap: rideCtrl.openExternalNavigation,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.navigation,
                      color: AppColors.accent, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Address info
          _buildAddressRow(
            icon: Icons.circle,
            iconColor: AppColors.online,
            address: ride.pickupAddress,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Container(
              height: 16,
              width: 2,
              color: AppColors.divider,
            ),
          ),
          _buildAddressRow(
            icon: Icons.square,
            iconColor: AppColors.error,
            address: ride.dropoffAddress,
          ),
          const SizedBox(height: 20),

          // Action button (changes based on ride state)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => _onActionPressed(rideCtrl),
              style: ElevatedButton.styleFrom(
                backgroundColor: _actionButtonColor(rideCtrl.rideState.value),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                _actionButtonText(rideCtrl.rideState.value),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressRow({
    required IconData icon,
    required Color iconColor,
    required String address,
  }) {
    return Row(
      children: [
        Icon(icon, size: 8, color: iconColor),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            address,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _onActionPressed(RideController ctrl) {
    switch (ctrl.rideState.value) {
      case RideState.navigatingToPickup:
      case RideState.accepted:
        ctrl.markArrivedAtPickup();
        break;
      case RideState.arrivedAtPickup:
        ctrl.startTrip();
        break;
      case RideState.onTrip:
      case RideState.navigatingToDropoff:
        ctrl.completeTrip();
        break;
      default:
        break;
    }
  }

  String _actionButtonText(RideState state) {
    switch (state) {
      case RideState.navigatingToPickup:
      case RideState.accepted:
        return "I've Arrived";
      case RideState.arrivedAtPickup:
        return 'Start Trip';
      case RideState.onTrip:
      case RideState.navigatingToDropoff:
        return 'Complete Trip';
      default:
        return 'Action';
    }
  }

  Color _actionButtonColor(RideState state) {
    switch (state) {
      case RideState.navigatingToPickup:
      case RideState.accepted:
        return AppColors.accent;
      case RideState.arrivedAtPickup:
        return AppColors.warning;
      case RideState.onTrip:
      case RideState.navigatingToDropoff:
        return AppColors.online;
      default:
        return AppColors.primary;
    }
  }

  String _stateLabel(RideState state) {
    switch (state) {
      case RideState.navigatingToPickup:
        return 'Navigating to Pickup';
      case RideState.accepted:
        return 'Ride Accepted';
      case RideState.arrivedAtPickup:
        return 'Waiting for Passenger';
      case RideState.onTrip:
        return 'Trip in Progress';
      case RideState.navigatingToDropoff:
        return 'Navigating to Drop-off';
      case RideState.completed:
        return 'Completed';
      default:
        return 'Idle';
    }
  }

  Color _stateColor(RideState state) {
    switch (state) {
      case RideState.navigatingToPickup:
      case RideState.accepted:
        return AppColors.accent;
      case RideState.arrivedAtPickup:
        return AppColors.warning;
      case RideState.onTrip:
      case RideState.navigatingToDropoff:
        return AppColors.online;
      case RideState.completed:
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showCancelDialog(BuildContext context, RideController ctrl) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text('Are you sure you want to cancel this ride?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ctrl.cancelRide();
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
