import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class ResetPasswordController {
  void onCancel() {
    Get.offNamed(AppRoutes.login);
  }

  Future<void> onResetPassword(String identifier, String newPassword) async {
    await AuthService.instance.startSession(identifier);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    Get.offNamed(AppRoutes.home);
  }
}