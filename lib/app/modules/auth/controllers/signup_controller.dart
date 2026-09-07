import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../routes/app_routes.dart';

class SignupController extends GetxController {
  final AuthService _auth = AuthService.to;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxnString errorText = RxnString();
  final RxBool obscurePassword = true.obs;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmController.text;
    if (email.isEmpty || password.isEmpty) {
      errorText.value = 'Enter an email and password.';
      return;
    }
    if (password.length < 6) {
      errorText.value = 'Password must be at least 6 characters.';
      return;
    }
    if (password != confirm) {
      errorText.value = "Passwords don't match.";
      return;
    }
    isLoading.value = true;
    errorText.value = null;
    final error = await _auth.registerWithEmail(email: email, password: password);
    isLoading.value = false;
    if (error != null) {
      errorText.value = error;
      return;
    }
    // Fresh account, no Users doc yet - AuthService's auth-state listener
    // has already set needsOnboarding by the time registerWithEmail returns.
    Get.offAllNamed(Routes.onboarding);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
