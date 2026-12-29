import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../models/otp_model.dart';
import '../controllers/otp_controller.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _model = const OtpModel();
  final _controller = OtpController();
  late final Map<String, dynamic> _args = _parseArgs();
  late final String _phone = (_args['phone'] as String?) ?? '';
  late final List<TextEditingController> _boxes =
      List.generate(_boxCount, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes =
      List.generate(_boxCount, (_) => FocusNode());
  static const int _boxCount = 4;

  Map<String, dynamic> _parseArgs() {
    final raw = Get.arguments;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is String) return <String, dynamic>{'phone': raw, 'source': 'login'};
    return <String, dynamic>{'phone': '', 'source': 'login'};
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.snackbar(
        'OTP Sent',
        'Demo OTP: ${_controller.otpCode}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.buttonBg,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    });
  }

  @override
  void dispose() {
    for (final controller in _boxes) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onBoxChanged(int index, String value) {
    if (value.isNotEmpty && index < _boxCount - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _onVerifyPressed() {
    FocusScope.of(context).unfocus();
    _controller.onProceed(_args);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(color: AppColors.background),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: Get.back,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.title,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.buttonBg.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sms_outlined,
                      size: 40,
                      color: AppColors.buttonBg,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _model.title,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 26,
                          letterSpacing: 1,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${_model.subtitlePrefix}$_phone',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.subtitle,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 36),
                  _buildOtpBoxes(),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _onVerifyPressed,
                      child: Text(
                        _model.verifyLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _model.resendHint,
                        style: const TextStyle(
                          color: AppColors.subtitle,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: _controller.resend,
                        child: Text(
                          _model.resendLink,
                          style: const TextStyle(
                            color: AppColors.title,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_boxCount, (index) {
        return SizedBox(
          width: 64,
          height: 64,
          child: TextField(
            controller: _boxes[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            maxLength: 1,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.title,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (value) => _onBoxChanged(index, value),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.circleBg,
              border: InputBorder.none,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.circleBg, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.buttonBg,
                  width: 1.5,
                ),
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        );
      }),
    );
  }
}