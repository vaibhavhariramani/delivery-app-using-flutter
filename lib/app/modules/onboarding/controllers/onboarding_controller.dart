import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../routes/app_routes.dart';

class NearbyShopOption {
  final String id;
  final String name;
  final double distanceKm;

  const NearbyShopOption({required this.id, required this.name, required this.distanceKm});
}

/// Rider application / onboarding: collects everything
/// `AuthService.completeOnboarding` needs, one focused question per step -
/// see `docs/architecture` for why this write is allowed by
/// `firestore.rules` even though nothing here is staff-reviewed.
class OnboardingController extends GetxController {
  final AuthService _auth = AuthService.to;

  static const int stepCount = 5;
  final RxInt step = 0.obs;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController areaController = TextEditingController();

  final Rx<double?> latitude = Rx<double?>(null);
  final Rx<double?> longitude = Rx<double?>(null);
  final RxBool locating = false.obs;
  final RxnString locationError = RxnString();

  /// Monday=1 .. Sunday=7, matching `DateTime.weekday`.
  final RxSet<int> workingDays = <int>{1, 2, 3, 4, 5}.obs;
  final Rx<TimeOfDay> startTime = const TimeOfDay(hour: 9, minute: 0).obs;
  final Rx<TimeOfDay> endTime = const TimeOfDay(hour: 21, minute: 0).obs;

  /// true = "any nearby delivery"; false = "selected stores only".
  final RxBool anyNearbyDelivery = true.obs;
  final RxList<NearbyShopOption> nearbyShops = <NearbyShopOption>[].obs;
  final RxBool loadingShops = false.obs;
  final RxSet<String> selectedShopIds = <String>{}.obs;

  final RxBool agreedToTerms = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorText = RxnString();

  @override
  void onInit() {
    super.onInit();
    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      nameController.text = user.displayName ?? '';
    }
  }

  bool get canContinue {
    switch (step.value) {
      case 0:
        return nameController.text.trim().isNotEmpty && phoneController.text.trim().length >= 7;
      case 1:
        return latitude.value != null && longitude.value != null;
      case 2:
        return workingDays.isNotEmpty && _minutesOf(startTime.value) < _minutesOf(endTime.value);
      case 3:
        return anyNearbyDelivery.value || selectedShopIds.isNotEmpty;
      case 4:
        return agreedToTerms.value;
      default:
        return false;
    }
  }

  int _minutesOf(TimeOfDay t) => t.hour * 60 + t.minute;

  void next() {
    if (!canContinue) return;
    if (step.value == stepCount - 1) {
      finish();
      return;
    }
    step.value++;
  }

  void back() {
    if (step.value == 0) return;
    step.value--;
  }

  Future<void> useCurrentLocation() async {
    locationError.value = null;
    locating.value = true;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        locationError.value = 'Turn on location services to continue.';
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        locationError.value = 'Location permission is required to apply as a rider.';
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      unawaited(_loadNearbyShops());
    } catch (_) {
      locationError.value = 'Could not get your location. Please try again.';
    } finally {
      locating.value = false;
    }
  }

  Future<void> _loadNearbyShops() async {
    if (latitude.value == null || longitude.value == null) return;
    loadingShops.value = true;
    try {
      final snap = await FirebaseFirestore.instance.collection('Shops').limit(60).get();
      final List<NearbyShopOption> options = [];
      for (final doc in snap.docs) {
        final data = doc.data();
        // Firestore field names are `latitude`/`longitude` (stored as
        // strings, per docs/architecture/DELIVERY_RADIUS.md's Coordinates
        // table) - `lat`/`lon` are just the Dart model's shorter property
        // names in the Client/Admin apps, not what's actually on the doc.
        final lat = double.tryParse(data['latitude']?.toString() ?? '');
        final lon = double.tryParse(data['longitude']?.toString() ?? '');
        if (lat == null || lon == null) continue;
        final distanceKm =
            Geolocator.distanceBetween(latitude.value!, longitude.value!, lat, lon) / 1000;
        options.add(NearbyShopOption(
          id: doc.id,
          name: (data['name'] ?? 'Store').toString(),
          distanceKm: distanceKm,
        ));
      }
      options.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      nearbyShops.assignAll(options.take(30));
    } catch (_) {
      // A missing store list isn't fatal - "any nearby delivery" still works
      // with no shops loaded; only the "selected stores" path needs this.
    } finally {
      loadingShops.value = false;
    }
  }

  void toggleShop(String shopId) {
    if (selectedShopIds.contains(shopId)) {
      selectedShopIds.remove(shopId);
    } else {
      selectedShopIds.add(shopId);
    }
  }

  void toggleDay(int weekday) {
    if (workingDays.contains(weekday)) {
      workingDays.remove(weekday);
    } else {
      workingDays.add(weekday);
    }
  }

  Future<void> finish() async {
    if (!canContinue || isSubmitting.value) return;
    isSubmitting.value = true;
    errorText.value = null;
    final error = await _auth.completeOnboarding(
      fullName: nameController.text.trim(),
      phone: phoneController.text.trim(),
      latitude: latitude.value!,
      longitude: longitude.value!,
      areaLabel: areaController.text.trim(),
      workingDays: (workingDays.toList()..sort()),
      startTimeMinutes: _minutesOf(startTime.value),
      endTimeMinutes: _minutesOf(endTime.value),
      anyNearbyDelivery: anyNearbyDelivery.value,
      preferredShopIds: anyNearbyDelivery.value ? const [] : selectedShopIds.toList(),
    );
    isSubmitting.value = false;
    if (error != null) {
      errorText.value = error;
      return;
    }
    Get.offAllNamed(Routes.home);
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    areaController.dispose();
    super.onClose();
  }
}
