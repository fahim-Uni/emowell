class GenderModel {
  final String title;
  final String description;
  final String buttonLabel;
  final List<String> options;

  const GenderModel({
    this.title = 'Select your gender',
    this.description = 'This helps us personalise your experience',
    this.buttonLabel = 'Continue',
    this.options = const ['Male', 'Female', 'Other', 'Prefer not to say'],
  });
}
