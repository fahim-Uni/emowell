import 'package:get/get.dart';
import '../routes/app_routes.dart';

class WelcomeController {
  void onLogin() {
    Get.toNamed(AppRoutes.login);
  }

  void onSignUp() {
    Get.toNamed(AppRoutes.signup);
  }
}
