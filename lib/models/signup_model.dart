class SignUpModel {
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
  final String termsPrefix;
  final String termsLink;
  final String and;
  final String privacyLink;
  final String signUpLabel;
  final String sendOtpLabel;
  final String dividerLabel;
  final String googleLabel;
  final String accountExistLabel;
  final String loginLabel;

  const SignUpModel({
    this.title = 'Create an Account',
    this.subtitle = 'Create your account to get started',
    this.phoneTabLabel = 'Phone Number',
    this.usernameTabLabel = 'Username',
    this.phoneHint = 'Enter your phone number',
    this.usernameHint = 'Username',
    this.invalidPhone = 'Please enter a valid phone number',
    this.invalidUsername =
        'Username must be 3-20 characters (letters, numbers, . and _)',
    this.invalidPassword = 'Please enter your password',
    this.passwordHint = 'Create a password',
    this.termsPrefix = 'I agree with ',
    this.termsLink = 'terms and conditions',
    this.and = ' and ',
    this.privacyLink = 'privacy policy',
    this.signUpLabel = 'Sign Up',
    this.sendOtpLabel = 'Send OTP',
    this.dividerLabel = 'Or sign up with',
    this.googleLabel = 'Google',
    this.accountExistLabel = 'Already have an account? ',
    this.loginLabel = 'Login',
  });
}