import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/login_model.dart';
import '../models/country_code.dart';
import '../controllers/login_controller.dart';
import 'country_sheet.dart';

enum _LoginMode { phone, username }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _model = const LoginModel();
  final _controller = LoginController();
  _LoginMode _loginMode = _LoginMode.phone;
  CountryCode _country = CountryCodes.all.first;
  String? _phoneError;
  String? _usernameError;
  String? _passwordError;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _pickCountry() async {
    final selected = await showCountryBottomSheet(context, selected: _country);
    if (selected != null) {
      setState(() => _country = selected);
    }
  }

  bool _validatePhone() {
    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 7 || digits.length > 15) {
      setState(() => _phoneError = _model.invalidPhone);
      return false;
    }
    setState(() => _phoneError = null);
    return true;
  }

  bool _validateUsername() {
    final username = _usernameController.text.trim();
    final regex = RegExp(r'^[A-Za-z0-9._]{3,20}$');
    if (!regex.hasMatch(username)) {
      setState(() => _usernameError = _model.invalidUsername);
      return false;
    }
    setState(() => _usernameError = null);
    return true;
  }

  bool _validatePassword() {
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = _model.invalidPassword);
      return false;
    }
    setState(() => _passwordError = null);
    return true;
  }

  void _onLoginPressed() async {
    FocusScope.of(context).unfocus();
    if (_loginMode == _LoginMode.phone) {
      if (!_validatePhone()) return;
      setState(() => _isLoading = true);
      await _controller.onPhoneLogin(
        '${_country.dialCode} ${_phoneController.text.trim()}',
      );
      if (mounted) setState(() => _isLoading = false);
    } else {
      final usernameValid = _validateUsername();
      final passwordValid = _validatePassword();
      if (!usernameValid || !passwordValid) return;
      setState(() => _isLoading = true);
      await _controller.onUsernameLogin(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        color: AppColors.background,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  child: Container(
                    width: constraints.maxWidth - 64,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          // Title
                          Text(
                            'Login',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 14),
                          // Heading
                          Text(
                            _model.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.title,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Quote
                          Text(
                            _model.subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.subtitle,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          // Login mode toggle
                          _buildModeToggle(),
                          const SizedBox(height: 12),
                          // Fields
                          if (_loginMode == _LoginMode.phone)
                            _buildPhoneField()
                          else ...[
                            _buildTextField(
                              controller: _usernameController,
                              hint: _model.usernameHint,
                              icon: Icons.person_outline,
                              error: _usernameError,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) {
                                if (_usernameError != null) {
                                  setState(() => _usernameError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildTextField(
                              controller: _passwordController,
                              hint: _model.passwordHint,
                              icon: Icons.lock_outline,
                              isPassword: true,
                              obscure: _obscurePassword,
                              error: _passwordError,
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              onToggle: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                          ],
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _onLoginPressed,
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                        _loginMode == _LoginMode.phone
                                            ? _model.sendOtpLabel
                                            : _model.loginLabel,
                                      ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDivider(_model.dividerLabel),
                          const SizedBox(height: 14),
                          _buildSocialButton(
                            _model.googleLabel,
                            'assets/images/google.png',
                            null,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _model.noAccountLabel,
                                style: const TextStyle(
                                  color: AppColors.subtitle,
                                  fontSize: 13,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _controller.onSignUp(),
                                child: Text(
                                  _model.signUpLabel,
                                  style: const TextStyle(
                                    color: AppColors.title,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.circleBg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _buildModeOption(_LoginMode.phone, _model.phoneTabLabel),
          _buildModeOption(_LoginMode.username, _model.usernameTabLabel),
        ],
      ),
    );
  }

  Widget _buildModeOption(_LoginMode mode, String label) {
    final isActive = _loginMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _loginMode = mode;
          _phoneError = null;
          _usernameError = null;
          _passwordError = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? AppColors.buttonBg : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.subtitle,
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.circleBg,
            borderRadius: BorderRadius.circular(14),
            border: _phoneError != null
                ? Border.all(color: Colors.red.shade300, width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              _buildCountrySelector(),
              Container(
                width: 1,
                height: 24,
                color: AppColors.subtitle.withValues(alpha: 0.3),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: AppColors.title, fontSize: 14),
                  onChanged: (_) {
                    if (_phoneError != null) {
                      setState(() => _phoneError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: _model.phoneHint,
                    hintStyle: const TextStyle(
                      color: AppColors.subtitle,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: AppColors.subtitle,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_phoneError != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6),
            child: Text(
              _phoneError!,
              style: TextStyle(
                color: Colors.red.shade400,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCountrySelector() {
    return InkWell(
      onTap: _pickCountry,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_country.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text(
              _country.dialCode,
              style: const TextStyle(
                color: AppColors.title,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.subtitle, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
    String? error,
    ValueChanged<String>? onChanged,
    TextInputAction textInputAction = TextInputAction.done,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.circleBg,
            borderRadius: BorderRadius.circular(14),
            border: error != null
                ? Border.all(color: Colors.red.shade300, width: 1.5)
                : null,
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword ? obscure : false,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onChanged: onChanged,
            style: const TextStyle(color: AppColors.title, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.subtitle, fontSize: 13),
              prefixIcon: Icon(icon, color: AppColors.subtitle, size: 20),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.subtitle,
                        size: 20,
                      ),
                      onPressed: onToggle,
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6),
            child: Text(
              error,
              style: TextStyle(
                color: Colors.red.shade400,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSocialButton(
    String label,
    String assetPath,
    VoidCallback? onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.circleBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TextButton.icon(
          onPressed: onPressed,
          icon: Image.asset(assetPath, width: 20, height: 20),
          label: Text(
            label,
            style: const TextStyle(
              color: AppColors.title,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.title,
            disabledForegroundColor: AppColors.title,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(String text) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: AppColors.subtitle.withValues(alpha: 0.3)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: const TextStyle(color: AppColors.subtitle, fontSize: 12),
          ),
        ),
        Expanded(
          child: Divider(color: AppColors.subtitle.withValues(alpha: 0.3)),
        ),
      ],
    );
  }
}