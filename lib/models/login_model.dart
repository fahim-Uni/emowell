class LoginModel {
  final String title;
  final String subtitle;
  final String phoneTabLabel;
  final String usernameTabLabel;
  final String phoneHint;
  final String usernameHint;
  final String invalidPhone;
  final String invalidUsername;
  final String invalidPassword;
  final String passwordHint;
  final String forgotLabel;
  final String loginLabel;
  final String sendOtpLabel;
  final String dividerLabel;
  final String noAccountLabel;
  final String signUpLabel;
  final String googleLabel;

  const LoginModel({
    this.title = 'Welcome Back',
    this.subtitle = 'Sign in to continue to your account',
    this.phoneTabLabel = 'Phone Number',
    this.usernameTabLabel = 'Username',
    this.phoneHint = 'Enter your phone number',
    this.usernameHint = 'Username',
    this.invalidPhone = 'Please enter a valid phone number',
    this.invalidUsername =
        'Username must be 3-20 characters (letters, numbers, . and _)',
    this.invalidPassword = 'Please enter your password',
    this.passwordHint = 'Enter your password',
    this.forgotLabel = 'Forgot password?',
    this.loginLabel = 'Login',
    this.sendOtpLabel = 'Send OTP',
    this.dividerLabel = 'Or login with',
    this.noAccountLabel = "Don't have an account? ",
    this.signUpLabel = 'Sign up',
    this.googleLabel = 'Google',
  });
}
