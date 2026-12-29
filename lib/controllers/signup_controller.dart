import 'package:get/get.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../views/nickname_screen.dart';
import '../services/auth_service.dart';

class SignUpController {
  void onBack() {
    Get.back();
  }

  void onPhoneSignUp(String phone) {
    Get.toNamed(
      AppRoutes.otp,
      arguments: <String, dynamic>{
        'phone': phone,
        'source': 'signup',
      },
    );
  }

  Future<void> onSignUp(String identifier, String password) async {
    await AuthService.instance.startSession(identifier);
    final model = UserModel(
      name: identifier,
      email: identifier,
      phone: '',
      password: password,
    );
    Get.to(() => NicknameScreen(user: model));
  }

  void onLogin() {
    Get.toNamed(AppRoutes.login);
  }
}