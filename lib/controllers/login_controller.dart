import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class LoginController {
  Future<void> onPhoneLogin(String phone) async {
    Get.toNamed(
      AppRoutes.otp,
      arguments: <String, dynamic>{
        'phone': phone,
        'source': 'login',
      },
    );
  }

  Future<void> onUsernameLogin(String username, String password) async {
    await AuthService.instance.startSession(username);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    Get.offNamed(AppRoutes.home);
  }

  void onSignUp() {
    Get.offNamed(AppRoutes.signup);
  }
}