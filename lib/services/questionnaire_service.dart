class QuestionnaireService {
  QuestionnaireService._();
  static final QuestionnaireService instance = QuestionnaireService._();

  List<Map<String, dynamic>>? _answers;
  List<Map<String, dynamic>>? get answers => _answers;

  void setAnswers(List<Map<String, dynamic>> answers) {
    _answers = answers;
  }

  void clear() {
    _answers = null;
  }
}
