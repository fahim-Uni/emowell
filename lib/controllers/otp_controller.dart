import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../views/nickname_screen.dart';

class OtpController {
  String otpCode;

  OtpController({int length = 4})
      : otpCode = List.generate(length, (_) => Random().nextInt(10)).join();

  Future<void> onProceed(Map<String, dynamic> args) async {
    final source = args['source'];
    final phone = args['phone'];
    if (source == 'forgot') {
      Get.toNamed(AppRoutes.resetPassword, arguments: phone);
    } else if (source == 'signup') {
      await AuthService.instance.startSession(phone);
      final model = UserModel(
        name: phone,
        email: phone,
        phone: phone,
        password: '',
      );
      Get.to(() => NicknameScreen(user: model));
    } else {
      await AuthService.instance.startSession(phone);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      Get.offNamed(AppRoutes.home);
    }
  }

  void resend() {
    otpCode = List.generate(4, (_) => Random().nextInt(10)).join();
    Get.snackbar(
      'OTP Resent',
      'Demo OTP: $otpCode',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.buttonBg,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }
}