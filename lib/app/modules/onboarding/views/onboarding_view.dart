import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../brand/brand_config.dart';
import '../../../../theme/app_theme.dart';
import '../controllers/onboarding_controller.dart';

const List<String> _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(controller: controller),
            Expanded(
              child: Obx(
                () => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
                          .animate(animation),
                      child: child,
                    ),
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(controller.step.value),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: _stepContent(context, controller.step.value),
                  ),
                ),
              ),
            ),
            _BottomBar(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _stepContent(BuildContext context, int step) {
    switch (step) {
      case 0:
        return _BasicInfoStep(controller: controller);
      case 1:
        return _LocationStep(controller: controller);
      case 2:
        return _WorkingHoursStep(controller: controller);
      case 3:
        return _DeliveryPreferenceStep(controller: controller);
      case 4:
      default:
        return _TermsStep(controller: controller);
    }
  }
}

class _TopBar extends StatelessWidget {
  final OnboardingController controller;
  const _TopBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 24, 16),
      child: Obx(() {
        final step = controller.step.value;
        return Row(
          children: [
            IconButton(
              onPressed: step == 0 ? null : controller.back,
              icon: const Icon(Icons.arrow_back_rounded),
              color: step == 0 ? Colors.transparent : AppColors.textPrimaryOf(context),
            ),
            Expanded(
              child: Row(
                children: List.generate(OnboardingController.stepCount, (i) {
                  final bool filled = i <= step;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: filled
                            ? AppColors.primaryOf(context)
                            : AppColors.dividerOf(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final OnboardingController controller;
  const _BottomBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: Border(top: BorderSide(color: AppColors.dividerOf(context))),
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final isLast = controller.step.value == OnboardingController.stepCount - 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.errorText.value != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    controller.errorText.value!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13),
                  ),
                ),
              ElevatedButton(
                onPressed: (controller.canContinue && !controller.isSubmitting.value)
                    ? controller.next
                    : null,
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(isLast ? 'Start delivering' : 'Continue'),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _StepHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textSecondaryOf(context)),
          ),
        ],
      ),
    );
  }
}

class _BasicInfoStep extends StatelessWidget {
  final OnboardingController controller;
  const _BasicInfoStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepHeader(
          title: "Let's get you set up",
          subtitle: 'A few details before we match you with deliveries near you.',
        ),
        TextField(
          controller: controller.nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.badge_outlined)),
          onChanged: (_) => controller.step.refresh(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: controller.phoneController,
          keyboardType: TextInputType.phone,
          decoration:
              const InputDecoration(labelText: 'Phone number', prefixIcon: Icon(Icons.call_outlined)),
          onChanged: (_) => controller.step.refresh(),
        ),
      ],
    );
  }
}

class _LocationStep extends StatelessWidget {
  final OnboardingController controller;
  const _LocationStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepHeader(
          title: 'Where will you deliver from?',
          subtitle: "We'll use this to show you deliveries and stores nearby - not shared publicly.",
        ),
        Obx(() {
          final hasLocation = controller.latitude.value != null;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: hasLocation
                  ? AppColors.primaryOf(context).withValues(alpha: 0.08)
                  : AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasLocation ? AppColors.primaryOf(context) : AppColors.dividerOf(context),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  hasLocation ? Icons.check_circle_rounded : Icons.location_on_outlined,
                  color: AppColors.primaryOf(context),
                  size: 36,
                ),
                const SizedBox(height: 12),
                Text(
                  hasLocation ? 'Location captured' : 'Location not set yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (hasLocation) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${controller.latitude.value!.toStringAsFixed(4)}, '
                    '${controller.longitude.value!.toStringAsFixed(4)}',
                    style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12),
                  ),
                ],
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: controller.locating.value ? null : controller.useCurrentLocation,
                  icon: controller.locating.value
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(hasLocation ? 'Update location' : 'Use my current location'),
                ),
                if (controller.locationError.value != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    controller.locationError.value!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
        TextField(
          controller: controller.areaController,
          decoration: const InputDecoration(
            labelText: 'Neighborhood / area (optional)',
            prefixIcon: Icon(Icons.map_outlined),
            hintText: 'e.g. Malviya Nagar',
          ),
        ),
      ],
    );
  }
}

class _WorkingHoursStep extends StatelessWidget {
  final OnboardingController controller;
  const _WorkingHoursStep({required this.controller});

  Future<void> _pickTime(BuildContext context, bool isStart) async {
    final initial = isStart ? controller.startTime.value : controller.endTime.value;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    if (isStart) {
      controller.startTime.value = picked;
    } else {
      controller.endTime.value = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepHeader(
          title: 'When are you available?',
          subtitle: "Pick the days and hours you'd usually like to deliver. You can change this later.",
        ),
        Text('Working days', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        Obx(() => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (i) {
                final weekday = i + 1;
                final selected = controller.workingDays.contains(weekday);
                return ChoiceChip(
                  label: Text(_dayLabels[i]),
                  selected: selected,
                  onSelected: (_) => controller.toggleDay(weekday),
                );
              }),
            )),
        const SizedBox(height: 24),
        Text('Working hours', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        Obx(() => Row(
              children: [
                Expanded(
                  child: _TimeTile(
                    label: 'Start',
                    time: controller.startTime.value,
                    onTap: () => _pickTime(context, true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeTile(
                    label: 'End',
                    time: controller.endTime.value,
                    onTap: () => _pickTime(context, false),
                  ),
                ),
              ],
            )),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  const _TimeTile({required this.label, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dividerOf(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12)),
            const SizedBox(height: 4),
            Text(time.format(context),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _DeliveryPreferenceStep extends StatelessWidget {
  final OnboardingController controller;
  const _DeliveryPreferenceStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepHeader(
          title: 'How do you want to work?',
          subtitle: 'Choose how deliveries get matched to you.',
        ),
        Obx(() => Column(
              children: [
                _PreferenceCard(
                  title: 'Any nearby delivery',
                  subtitle: "Get offered pickups from any store within your delivery radius.",
                  icon: Icons.explore_outlined,
                  selected: controller.anyNearbyDelivery.value,
                  onTap: () => controller.anyNearbyDelivery.value = true,
                ),
                const SizedBox(height: 12),
                _PreferenceCard(
                  title: 'Selected stores only',
                  subtitle: "Only get offered pickups from stores you choose below.",
                  icon: Icons.storefront_outlined,
                  selected: !controller.anyNearbyDelivery.value,
                  onTap: () => controller.anyNearbyDelivery.value = false,
                ),
              ],
            )),
        Obx(() {
          if (controller.anyNearbyDelivery.value) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Stores near you', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                if (controller.loadingShops.value)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.nearbyShops.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No stores found near your location yet.',
                      style: TextStyle(color: AppColors.textSecondaryOf(context)),
                    ),
                  )
                else
                  ...controller.nearbyShops.map((shop) => Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: controller.selectedShopIds.contains(shop.id),
                        onChanged: (_) => controller.toggleShop(shop.id),
                        title: Text(shop.name),
                        subtitle: Text('${shop.distanceKm.toStringAsFixed(1)} km away'),
                        controlAffinity: ListTileControlAffinity.leading,
                      ))),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _PreferenceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PreferenceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryOf(context).withValues(alpha: 0.08)
              : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryOf(context) : AppColors.dividerOf(context),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryOf(context)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsStep extends StatelessWidget {
  final OnboardingController controller;
  const _TermsStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepHeader(
          title: 'One last thing',
          subtitle: 'Review and agree to the terms below to finish your application.',
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.dividerOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rider Terms of Service', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _termsParagraph(
                context,
                "You'll deliver as an independent contractor, not an employee of ${BrandConfig.operatorName} or "
                "the stores you pick up from. You choose which deliveries to accept and when you're "
                "available - the working hours you set here are a preference for matching, not a "
                'fixed shift.',
              ),
              const SizedBox(height: 14),
              Text('Pay & Wage Law', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _termsParagraph(
                context,
                'Delivery earnings are shown per completed delivery in the Earnings tab before you '
                'accept. As an independent contractor you are responsible for your own tax filings '
                'and for confirming your local minimum-wage and labor-classification rules apply to '
                'you the way this platform describes - this app does not provide legal or tax advice.',
              ),
              const SizedBox(height: 14),
              Text('Conduct & Safety', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _termsParagraph(
                context,
                'You agree to handle orders carefully, follow local traffic and safety laws, and '
                'treat merchants and customers respectfully. Repeated cancellations or safety '
                'complaints may affect your ability to receive new deliveries.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: controller.agreedToTerms.value,
              onChanged: (v) => controller.agreedToTerms.value = v ?? false,
              title: Text(
                'I have read and agree to the Rider Terms of Service, and confirm I meet '
                'applicable wage and labor-classification requirements for independent '
                'contractors in my area.',
                style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13),
              ),
            )),
      ],
    );
  }

  Widget _termsParagraph(BuildContext context, String text) => Text(
        text,
        style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13, height: 1.5),
      );
}
