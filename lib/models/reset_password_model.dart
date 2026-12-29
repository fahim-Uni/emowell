class ResetPasswordModel {
  final String title;
  final String subtitle;
  final String newPasswordHint;
  final String confirmPasswordHint;
  final String resetLabel;
  final String weakPassword;
  final String passwordMismatch;

  const ResetPasswordModel({
    this.title = 'Reset Password',
    this.subtitle = 'Enter your new password to continue',
    this.newPasswordHint = 'New password',
    this.confirmPasswordHint = 'Confirm new password',
    this.resetLabel = 'Reset Password',
    this.weakPassword = 'Password should be at least 6 characters.',
    this.passwordMismatch = 'Passwords do not match.',
  });
}