import 'package:get/get.dart';
import '../routes/app_routes.dart';

class ForgotPasswordController {
  void onBack() {
    Get.back();
  }

  void onSendReset(String phone) {
    Get.toNamed(
      AppRoutes.otp,
      arguments: <String, dynamic>{
        'phone': phone,
        'source': 'forgot',
      },
    );
  }
}