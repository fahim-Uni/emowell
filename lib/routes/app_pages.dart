import 'package:get/get.dart';
import 'app_routes.dart';
import '../views/splash_screen.dart';
import '../views/special_message_screen.dart';
import '../views/first_step_screen.dart';
import '../views/completing_screen.dart';
import '../views/question_screen.dart';
import '../views/create_screen.dart';
import '../views/welcome_screen.dart';
import '../views/login_screen.dart';
import '../views/signup_screen.dart';
import '../views/chat_screen.dart';
import '../views/forgot_password_screen.dart';
import '../views/otp_screen.dart';
import '../views/reset_password_screen.dart';
import '../views/main_screen.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final List<GetPage> pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.special, page: () => const SpecialMessageScreen()),
    GetPage(name: AppRoutes.firstStep, page: () => const FirstStepScreen()),
    GetPage(
      name: AppRoutes.completing,
      page: () => const CompletingScreen(),
    ),
    GetPage(name: AppRoutes.question, page: () => const QuestionScreen()),
    GetPage(name: AppRoutes.create, page: () => const CreateScreen()),
    GetPage(name: AppRoutes.welcome, page: () => const WelcomeScreen()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.signup, page: () => const SignUpScreen()),
    GetPage(name: AppRoutes.chat, page: () => const ChatScreen()),
    GetPage(name: AppRoutes.forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(name: AppRoutes.otp, page: () => const OtpScreen()),
    GetPage(name: AppRoutes.resetPassword, page: () => const ResetPasswordScreen()),
    GetPage(name: AppRoutes.home, page: () => const MainScreen()),
  ];
}
