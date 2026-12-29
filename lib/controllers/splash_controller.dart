import 'package:get/get.dart';
import '../routes/app_routes.dart';

class SplashController {
  void onGetStarted() {
    Get.toNamed(AppRoutes.login);
  }
}
