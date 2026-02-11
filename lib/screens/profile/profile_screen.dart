import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../models/driver_stats_model.dart';
import '../../config/app_colors.dart';

/// Driver profile screen showing personal info and statistics.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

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
          'My Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => _showEditNameDialog(context, controller),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final stats = controller.stats.value;
        // ignore: unused_local_variable
        final driver = controller.driver.value; // Ensure driver is observed

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ==================== HEADER ====================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    // Profile Image
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: stats?.profileImageUrl.isNotEmpty == true
                          ? ClipOval(
                              child: Image.network(
                                stats!.profileImageUrl,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person, size: 50, color: AppColors.primary),
                              ),
                            )
                          : const Icon(Icons.person, size: 50, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    // Name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            controller.driver.value?.name ?? 'Captain',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 8),
                         GestureDetector(
                          onTap: () => _showEditNameDialog(context, controller),
                          child: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${stats?.rating.toStringAsFixed(1) ?? '5.0'}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ==================== STATS GRID ====================
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.3,
                children: [
                   _buildStatCard(
                    icon: Icons.check_circle_outline,
                    iconColor: Colors.green,
                    value: '${stats?.totalCompletedTrips ?? 0}',
                    label: 'Completed Trips',
                  ),
                  _buildStatCard(
                    icon: Icons.cancel_outlined,
                    iconColor: Colors.redAccent,
                    value: '${stats?.totalCancelledTrips ?? 0}',
                    label: 'Cancelled Trips',
                  ),
                  _buildStatCard(
                    icon: Icons.directions_car_outlined,
                    iconColor: AppColors.primary,
                    value: '${stats?.totalKilometers.toStringAsFixed(1) ?? 0} km',
                    label: 'Total Distance',
                  ),
                  _buildStatCard(
                    icon: Icons.access_time,
                    iconColor: Colors.orange,
                    value: '${stats?.totalOnlineHours.toStringAsFixed(1) ?? 0} hrs',
                    label: 'Online Hours',
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showEditNameDialog(BuildContext context, ProfileController controller) {
    final TextEditingController nameController = TextEditingController(
      text: controller.driver.value?.name ?? '',
    );

    Get.defaultDialog(
      title: 'Edit Name',
      titleStyle: const TextStyle(
        fontSize: 18, 
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppColors.background,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
      ),
      confirm: SizedBox(
        width: 120,
        child: ElevatedButton(
          onPressed: () {
            if (nameController.text.trim().isNotEmpty) {
              controller.updateProfile(name: nameController.text.trim());
              Get.back();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: const Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ),
      cancel: SizedBox(
        width: 120,
        child: TextButton(
          onPressed: () => Get.back(),
           style: TextButton.styleFrom(
             padding: const EdgeInsets.symmetric(vertical: 12),
           ),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
      ),
      radius: 16,
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
