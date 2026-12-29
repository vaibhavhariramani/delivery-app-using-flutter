import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../../services/rider_service.dart';
import '../../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthService authService = AuthService.to;
  final RiderService riderService = RiderService.to;

  static const List<String> vehicleTypes = ['Bike', 'Scooter', 'Car', 'Bicycle'];

  Future<void> updateVehicleType(String vehicleType) {
    return riderService.updateVehicleType(vehicleType);
  }

  final RxBool isDeleting = false.obs;

  /// Returns null when the account is gone, or a message for the rider.
  Future<String?> deleteAccount() async {
    isDeleting.value = true;
    try {
      riderService.stopTracking();
      if (!await authService.deleteAccount()) {
        await logout();
        return 'For your security, please sign in again, then delete your account.';
      }
      Get.offAllNamed(Routes.login);
      return null;
    } catch (_) {
      return 'Could not delete your account. Please try again.';
    } finally {
      isDeleting.value = false;
    }
  }

  Future<void> logout() async {
    await riderService.goOffline();
    await authService.logout();
    Get.offAllNamed(Routes.login);
  }
}
