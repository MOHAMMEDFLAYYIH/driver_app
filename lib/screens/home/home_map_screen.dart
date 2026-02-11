import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/ride_controller.dart';
import '../../config/app_colors.dart';
import '../../widgets/online_status_bar.dart';
import '../../widgets/ride_request_popup.dart';
import '../../controllers/profile_controller.dart';
import '../../models/driver_model.dart';

/// Main driver home screen with Google Map, online/offline toggle,
/// today's stats, drawer menu, and incoming ride request popup.
class HomeMapScreen extends GetView<HomeController> {
  const HomeMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          // ==================== GOOGLE MAP ====================
          Obx(() => controller.isMapLoading.value
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      controller.currentPosition.value?.latitude ?? 33.3152,
                      controller.currentPosition.value?.longitude ?? 44.3661,
                    ),
                    zoom: 15.0,
                  ),
                  onMapCreated: (GoogleMapController mapCtrl) {
                    if (!controller.mapController.isCompleted) {
                      controller.mapController.complete(mapCtrl);
                    }
                  },
                  markers: controller.markers,
                  polylines: controller.polylines,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  compassEnabled: false,
                  mapToolbarEnabled: false,
                )),

          // ==================== TOP: STATUS BAR ====================
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                // Menu button
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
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
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.menu, color: AppColors.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => OnlineStatusBar(
                        isOnline: controller.isOnline.value,
                        onToggle: controller.toggleOnlineStatus,
                      )),
                ),
              ],
            ),
          ),

          // ==================== RE-CENTER BUTTON ====================
          Positioned(
            right: 16,
            bottom: 200,
            child: GestureDetector(
              onTap: controller.recenterMap,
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
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.my_location, color: AppColors.accent),
              ),
            ),
          ),

          // ==================== BOTTOM: TODAY'S STATS ====================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  24, 20, 24, MediaQuery.of(context).padding.bottom + 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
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

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          icon: Icons.monetization_on_outlined,
                          iconColor: AppColors.online,
                          label: "Today's Earnings",
                          valueWidget: Obx(() => Text(
                                '\$${controller.todayEarnings.value.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              )),
                        ),
                      ),
                      Container(
                          width: 1, height: 50, color: AppColors.divider),
                      Expanded(
                        child: _buildStatItem(
                          icon: Icons.route_outlined,
                          iconColor: AppColors.accent,
                          label: 'Trips',
                          valueWidget: Obx(() => Text(
                                '${controller.todayTrips.value}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              )),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Earnings button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Get.toNamed('/earnings'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'View Earnings',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==================== RIDE REQUEST POPUP OVERLAY ====================
          Obx(() {
            final request = controller.incomingRequest.value;
            if (request == null) return const SizedBox.shrink();

            return Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: RideRequestPopup(
                request: request,
                onAccept: () {
                  final rideCtrl = Get.find<RideController>();
                  rideCtrl.acceptRide(request);
                  controller.clearIncomingRequest();
                },
                onReject: () {
                  final rideCtrl = Get.find<RideController>();
                  rideCtrl.rejectRide(request);
                  controller.clearIncomingRequest();
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Widget valueWidget,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 4),
        valueWidget,
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    // Ensure ProfileController is available
    final profileController = Get.find<ProfileController>();

    return Drawer(
      backgroundColor: AppColors.surface,
      elevation: 0,
      width: MediaQuery.of(context).size.width * 0.75,
      child: Column(
        children: [
          // ==================== CUSTOM HEADER ====================
          Obx(() {
            final driver = profileController.driver.value;
            // ignore: unused_local_variable
            final stats = profileController.stats.value;
            
            return Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 24, 24, 24),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  // Profile Image with Border
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      backgroundImage: (driver?.profileImageUrl.isNotEmpty ?? false)
                          ? NetworkImage(driver!.profileImageUrl)
                          : null,
                      child: (driver?.profileImageUrl.isEmpty ?? true)
                          ? const Icon(Icons.person, size: 36, color: AppColors.primary)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Name and Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver?.name ?? 'Captain',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                             Text(
                              driver?.vehicle.plateNumber ?? 'Loading...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Rating Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              driver?.rating.toStringAsFixed(1) ?? "5.0",
                              style: const TextStyle(
                                color: Colors.white, 
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          // ==================== MENU ITEMS ====================
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              children: [
                _buildDrawerItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Dashboard',
                  onTap: () => Get.back(),
                  isActive: true, // Assuming we are on home
                ),
                _buildDrawerItem(
                  icon: Icons.history_rounded,
                  label: 'Trip History',
                  onTap: () => Get.toNamed('/trips'),
                ),
                _buildDrawerItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Earnings',
                  onTap: () => Get.toNamed('/earnings'),
                ),
                _buildDrawerItem(
                  icon: Icons.person_outline_rounded,
                  label: 'My Profile',
                  onTap: () => Get.toNamed('/profile'),
                ),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Divider(height: 1, color: AppColors.divider),
                ),

                const Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 8),
                  child: Text(
                    'APPLICATIONS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                
                 _buildDrawerItem(
                  icon: Icons.directions_car_filled_outlined,
                  label: 'Vehicle Details',
                  onTap: () {
                     Get.back();
                     Get.toNamed('/profile'); // Shortcut to profile for now
                  },
                ),
                 _buildDrawerItem(
                  icon: Icons.folder_shared_outlined,
                  label: 'Documents',
                  onTap: () {
                     Get.back();
                     Get.snackbar(
                      'Coming Soon', 
                      'Document management will be available in the next update.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.primary,
                      colorText: Colors.white,
                    );
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
                
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => Get.toNamed('/settings'),
                ),
              ],
            ),
          ),

          // ==================== FOOTER ====================
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: InkWell(
              onTap: () {
                // Get.find<AuthController>().signOut();
                Get.offAllNamed('/login');
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                    SizedBox(width: 12),
                    Text(
                      'Sign Out',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: isActive ? AppColors.primary.withOpacity(0.05) : Colors.transparent,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent, // AppColors.surface.withOpacity(0.5)
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon, 
            size: 20, 
            color: isActive ? Colors.white : AppColors.textSecondary
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
        trailing: isActive 
          ? Container(
              width: 6, 
              height: 6, 
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ) 
          : null,
        minLeadingWidth: 0,
      ),
    );
  }
}
