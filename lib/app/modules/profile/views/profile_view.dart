import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../brand/brand_config.dart';
import '../../../../theme/app_theme.dart';
import '../../shops/shop_widgets.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Obx(() {
            final rider = controller.authService.rider.value;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryOf(context).withValues(alpha: 0.1),
                      backgroundImage:
                          (rider?.photoUrl != null && rider!.photoUrl!.isNotEmpty)
                              ? NetworkImage(rider.photoUrl!)
                              : null,
                      child: (rider?.photoUrl == null || rider!.photoUrl!.isEmpty)
                          ? Icon(Icons.person, color: AppColors.primaryOf(context), size: 28)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rider?.fullName.isEmpty ?? true ? 'Rider' : rider!.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(rider?.phone ?? '',
                              style: TextStyle(color: AppColors.textSecondaryOf(context))),
                          Text(rider?.email ?? '',
                              style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Vehicle', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Obx(() => Wrap(
                        spacing: 8,
                        children: ProfileController.vehicleTypes.map((type) {
                          final selected = controller.riderService.status.value.vehicleType == type;
                          return ChoiceChip(
                            label: Text(type),
                            selected: selected,
                            onSelected: (_) => controller.updateVehicleType(type),
                            selectedColor: AppColors.primaryOf(context).withValues(alpha: 0.15),
                            labelStyle: TextStyle(
                              color: selected
                                  ? AppColors.primaryOf(context)
                                  : AppColors.textPrimaryOf(context),
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const MyShopsCard(),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout, color: AppColors.danger),
            label: const Text('Log out', style: TextStyle(color: AppColors.danger)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
          ),
          const SizedBox(height: 12),
          if (BrandConfig.privacyPolicyUrl.isNotEmpty)
            TextButton(
              onPressed: () => launchUrl(Uri.parse(BrandConfig.privacyPolicyUrl),
                  mode: LaunchMode.externalApplication),
              child: const Text('Privacy policy'),
            ),
          Obx(() => TextButton(
                onPressed: controller.isDeleting.value ? null : () => _confirmDelete(context),
                child: Text(controller.isDeleting.value ? 'Deleting…' : 'Delete account',
                    style: const TextStyle(color: AppColors.danger)),
              )),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
            'This permanently deletes your profile, location, vehicle and earnings totals, and '
            'your sign-in. Your name and phone stay on orders you already delivered, for the '
            'shop\'s records. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              final String? message = await controller.deleteAccount();
              Get.snackbar(message == null ? 'Account deleted' : 'Delete account',
                  message ?? 'Your account has been deleted.',
                  snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You\'ll be taken offline and signed out.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
