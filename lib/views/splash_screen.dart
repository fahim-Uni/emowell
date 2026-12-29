import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/splash_model.dart';
import '../controllers/splash_controller.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  static const _letters = ['E', 'M', 'O', ' ', 'W', 'E', 'L', 'L'];
  static const _total = 8;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _controller.addStatusListener(_onAnimationComplete);
    _controller.forward();
  }

  void _onAnimationComplete(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _checkLogin();
    }
  }

  Future<void> _checkLogin() async {
    if (!mounted) return;
    final user = AuthService.instance.currentUser;
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      if (isLoggedIn) {
        Get.offNamed(AppRoutes.home);
        return;
      }
    }
    _controller
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = const SplashModel();
    final controller = SplashController();
    final size = MediaQuery.of(context).size;
    final style = Theme.of(context).textTheme.headlineLarge!;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.15,
            child: _blob(size.width * 0.5, AppColors.circleLight),
          ),
          Positioned(
            bottom: -size.height * 0.1,
            left: -size.width * 0.15,
            child: _blob(
              size.width * 0.5,
              AppColors.circleDark.withValues(alpha: 0.35),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_total, (i) {
                        final tween = Tween(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _controller,
                            curve: Interval(
                              i / _total,
                              (i + 0.7) / _total,
                              curve: Curves.fastOutSlowIn,
                            ),
                          ),
                        );
                        return _letters[i] == ' '
                            ? const SizedBox(width: 12)
                            : Transform.scale(
                                scale: 0.6 + (tween.value * 0.4),
                                child: Opacity(
                                  opacity: tween.value,
                                  child: Text(_letters[i], style: style),
                                ),
                              );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  model.tagline,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(flex: 4),
                _buildButton(context, controller, model),
                const SizedBox(height: 16),
                Text(
                  model.version,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    SplashController splashController,
    SplashModel model,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () => splashController.onGetStarted(),
          child: Text(model.buttonLabel),
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
