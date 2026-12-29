import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../views/gender_sheet.dart';
import '../views/dob_sheet.dart';
import '../services/user_service.dart';
import '../services/questionnaire_service.dart';

class NicknameController {
  final isLoading = ValueNotifier<bool>(false);

  Future<void> onContinue(
    BuildContext context,
    UserModel user,
    String nickname,
  ) async {
    user.nickname = nickname;

    final gender = await showGenderBottomSheet(context);
    if (gender == null || !context.mounted) return;

    user.gender = gender;

    final result = await showDobBottomSheet(context, user);
    if (result == true && context.mounted) {
      isLoading.value = true;
      try {
        await UserService.instance.saveUserProfile(user);
        final answers = QuestionnaireService.instance.answers;
        if (answers != null && user.uid != null) {
          await UserService.instance
              .saveQuestionnaireAnswers(user.uid!, answers);
        }
        QuestionnaireService.instance.clear();
      } catch (_) {}
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      isLoading.value = false;
      Get.toNamed(AppRoutes.completing);
    }
  }

  void dispose() {
    isLoading.dispose();
  }
}
