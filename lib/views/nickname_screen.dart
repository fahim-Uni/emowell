import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/nickname_model.dart';
import '../models/user_model.dart';
import '../controllers/nickname_controller.dart';

class NicknameScreen extends StatefulWidget {
  final UserModel user;

  const NicknameScreen({super.key, required this.user});

  @override
  State<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends State<NicknameScreen> {
  final _nicknameController = TextEditingController();
  final _model = const NicknameModel();
  final _controller = NicknameController();
  String? _nicknameError;

  @override
  void dispose() {
    _nicknameController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  const SizedBox(height: 60),
                  Text(
                    _model.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w400,
                      color: AppColors.title,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _model.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.subtitle,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.circleBg,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: TextField(
                      controller: _nicknameController,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.title,
                      ),
                      decoration: InputDecoration(
                        hintText: _model.hint,
                        hintStyle: const TextStyle(
                          fontSize: 16,
                          color: AppColors.subtitle,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 18,
                        ),
                      ),
                      onChanged: (_) {
                        if (_nicknameError != null) {
                          setState(() => _nicknameError = null);
                        }
                      },
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          _controller.onContinue(
                            context,
                            widget.user,
                            value.trim(),
                          );
                        } else {
                          setState(() => _nicknameError = 'Please enter your name');
                        }
                      },
                    ),
                  ),

                  if (_nicknameError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _nicknameError!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.red.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = _nicknameController.text.trim();
                        if (name.isNotEmpty) {
                          _controller.onContinue(
                            context,
                            widget.user,
                            name,
                          );
                        } else {
                          setState(() =>
                              _nicknameError = 'Please enter your name');
                        }
                      },
                      child: Text(_model.buttonLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _controller.isLoading,
            builder: (context, loading, child) {
              if (!loading) return const SizedBox.shrink();
              return Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.buttonBg,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
