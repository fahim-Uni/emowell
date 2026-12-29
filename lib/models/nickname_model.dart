class NicknameModel {
  final String title;
  final String description;
  final String hint;
  final String buttonLabel;

  const NicknameModel({
    this.title = 'What do I call you?',
    this.description =
        'Our conversations are private and anonymous. No login is needed. Just set a nickname and we\'re good to go!',
    this.hint = 'Type a nickname...',
    this.buttonLabel = 'Continue',
  });
}
