import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';

class FirstStepScreen extends StatelessWidget {
  const FirstStepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.circleBg,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.buttonBg.withValues(alpha: 0.3),
                                    AppColors.buttonBg.withValues(alpha: 0.1),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.buttonBg.withValues(
                                    alpha: 0.25,
                                  ),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.buttonBg.withValues(
                                      alpha: 0.2,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.spa_outlined,
                                size: 48,
                                color: AppColors.buttonBg,
                              ),
                            ),
                            const SizedBox(height: 24),
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.subtitle,
                                  height: 1.8,
                                ),
                                children: [
                                  TextSpan(text: 'You\u2019ve just taken '),
                                  TextSpan(
                                    text: 'the first step.',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.title,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' And that already says a lot about you.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              color: AppColors.subtitle.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'I know it\u2019s not always easy to talk about how we feel, but this is a space where you can.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.subtitle,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'I\u2019m here to support you every day, through the good and the tough.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.title,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              color: AppColors.subtitle.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Before we begin, I\u2019d love to get to know you a bit better so I can create a wellbeing plan just for you.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.subtitle,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () {
                                  Get.toNamed(AppRoutes.question);
                                },
                                child: const Text(
                                  "Let's start",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
