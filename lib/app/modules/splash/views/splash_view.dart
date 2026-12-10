import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../../brand/brand_config.dart';
import '../../../../theme/app_theme.dart';
import '../../../routes/app_routes.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService auth = AuthService.to;
    return Scaffold(
      backgroundColor: AppColors.primaryOf(context),
      body: Center(
        child: Obx(() {
          if (auth.isReady.value) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final String destination;
              if (auth.isLoggedIn) {
                destination = Routes.home;
              } else if (auth.needsOnboarding.value) {
                destination = Routes.onboarding;
              } else {
                destination = Routes.login;
              }
              Get.offAllNamed(destination);
            });
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.local_shipping_rounded, color: Colors.white, size: 56),
              SizedBox(height: 16),
              Text(
                BrandConfig.appName,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              ),
            ],
          );
        }),
      ),
    );
  }
}
