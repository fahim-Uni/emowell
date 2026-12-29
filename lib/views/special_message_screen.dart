import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';

class SpecialMessageScreen extends StatelessWidget {
  const SpecialMessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'I have special message for you',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        color: AppColors.title,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  GestureDetector(
                    onDoubleTap: () {
                      Get.toNamed(AppRoutes.firstStep);
                    },
                    child: Transform.rotate(
                      angle: -20 * 3.1416 / 180,
                      child: Image.asset(
                        'assets/images/email.png',
                        width: size.width * 0.6,
                        color: AppColors.title,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'double tap to open it',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.subtitle,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(flex: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
