class OtpModel {
  final String title;
  final String subtitlePrefix;
  final String otpHint;
  final String verifyLabel;
  final String invalidOtp;
  final String resendHint;
  final String resendLink;

  const OtpModel({
    this.title = 'Verify OTP',
    this.subtitlePrefix = 'Enter the OTP sent to ',
    this.otpHint = 'Enter OTP',
    this.verifyLabel = 'Verify',
    this.invalidOtp = 'Invalid OTP. Please try again.',
    this.resendHint = "Didn't receive the code? ",
    this.resendLink = 'Resend',
  });
}