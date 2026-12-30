import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../theme/app_theme.dart';
import '../../../routes/app_routes.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryOf(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.local_shipping_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 24),
                  Text('Rider sign in',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in with the delivery account your shop or platform set up for you.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textSecondaryOf(context)),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Obx(() => TextField(
                        controller: controller.passwordController,
                        obscureText: controller.obscurePassword.value,
                        onSubmitted: (_) => controller.submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(controller.obscurePassword.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                            onPressed: () => controller.obscurePassword.value =
                                !controller.obscurePassword.value,
                          ),
                        ),
                      )),
                  const SizedBox(height: 8),
                  Obx(() => controller.errorText.value == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            controller.errorText.value!,
                            style: const TextStyle(
                                color: AppColors.danger, fontSize: 13),
                          ),
                        )),
                  const SizedBox(height: 24),
                  Obx(() => ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.submit,
                        child: controller.isLoading.value
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text('Sign in'),
                      )),
                  ...[
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('Or continue with',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color:
                                          AppColors.textSecondaryOf(context))),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Obx(() => OutlinedButton.icon(
                          onPressed: controller.isLoading.value
                              ? null
                              : controller.submitWithGoogle,
                          icon: Image.asset('assets/icons/google.png',
                              width: 20, height: 20),
                          label: const Text('Continue with Google'),
                        )),
                    // Sign in with Apple on iPhone, next to Google (App Store
                    // guideline 4.8).
                    if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                      const SizedBox(height: 16),
                      Obx(() => ElevatedButton.icon(
                            onPressed: controller.isLoading.value
                                ? null
                                : controller.submitWithApple,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.black),
                            ),
                            icon: const Icon(Icons.apple, size: 22),
                            label: const Text('Sign in with Apple'),
                          )),
                    ],
                  ],
                  const SizedBox(height: 28),
                  Center(
                    child: TextButton(
                      onPressed: () => Get.toNamed(Routes.signup),
                      child: RichText(
                        text: TextSpan(
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: AppColors.textSecondaryOf(context)),
                          children: [
                            const TextSpan(text: "New rider? "),
                            TextSpan(
                              text: 'Apply to deliver',
                              style: TextStyle(
                                color: AppColors.primaryOf(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
