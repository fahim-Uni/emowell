import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/mood_storage.dart';
import '../services/breathing_storage.dart' as exercise_storage;
import '../services/auth_service.dart';
import '../services/user_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final profile = await UserService.instance.getUserProfile(user.uid);
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.settings_outlined,
                    color: AppColors.buttonBg,
                    size: 26,
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.title,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildProfileCard(),
              const SizedBox(height: 24),
              _buildMenuItem(
                icon: Icons.logout,
                label: 'Logout',
                danger: true,
                trailing: Icons.arrow_forward_ios,
                onTap: () async {
                  unawaited(AuthService.instance.signOut());
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('isLoggedIn', false);
                  await MoodStorage.instance.clearAll();
                  await exercise_storage.ExerciseStorage.instance.clearAll();
                  Get.offAllNamed(AppRoutes.splash);
                },
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    if (_isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.withValues(alpha: 0.15),
        highlightColor: Colors.grey.withValues(alpha: 0.35),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 80,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final user = AuthService.instance.currentUser;
    final nickname = _profile?['nickname'] as String?;
    final email = _profile?['email'] as String? ?? user?.email ?? '';
    final gender = _profile?['gender'] as String?;
    final dob = _profile?['dob'] as String?;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.circleBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.buttonBg,
            child: Text(
              (nickname ?? email)[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nickname ?? 'User',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.title,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.subtitle,
                  ),
                ),
                if (gender != null || dob != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [gender, dob].whereType<String>().join(' · '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.versionText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool danger = false,
    IconData? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: danger
              ? const Color(0xFFFDE8E8)
              : AppColors.circleBg,
          borderRadius: BorderRadius.circular(16),
          border: danger
              ? Border.all(color: const Color(0xFFFECACA), width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: danger ? const Color(0xFFDC2626) : AppColors.buttonBg,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: danger ? FontWeight.w600 : FontWeight.w500,
                  color: danger ? const Color(0xFFDC2626) : AppColors.title,
                ),
              ),
            ),
            if (trailing != null)
              Icon(trailing, size: 20, color: danger ? const Color(0xFFDC2626) : AppColors.subtitle),
          ],
        ),
      ),
    );
  }
}
