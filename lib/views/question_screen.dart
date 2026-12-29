import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/questionnaire_service.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int _currentQuestion = 0;
  String? _selectedOption;
  double _sliderValue = 0;
  bool _isSliding = false;
  final Map<int, Map<String, dynamic>> _answers = {};

  @override
  void dispose() {
    super.dispose();
  }

  final _questions = [
    {
      'type': 'radio',
      'question': "How do you cope when you're feeling down?",
      'options': [
        'I isolate myself',
        'I talk to someone I trust',
        "I distract myself with hobbies",
        'I try to figure it out alone',
      ],
    },
    {
      'type': 'slider',
      'question': "How much is this affecting you?",
      'labels': ['Very Little', 'Some', 'A Lot', 'Too Much'],
    },
    {
      'type': 'radio',
      'question': 'How often do you feel anxious?',
      'options': ['Rarely', 'Sometimes', 'Often', 'Almost always'],
    },
    {
      'type': 'slider',
      'question': "How well do you sleep at night?",
      'labels': ['Very Poor', 'Fair', 'Good', 'Very Good'],
    },
    {
      'type': 'radio',
      'question': 'Who do you usually turn to for support?',
      'options': ['Family', 'Friends', 'Partner', 'No one'],
    },
    {
      'type': 'slider',
      'question': 'How would you rate your overall mood this week?',
      'labels': ['Very Low', 'Low', 'Okay', 'Good'],
    },
    {
      'type': 'radio',
      'question': "What's your main goal right now?",
      'options': [
        'Reduce stress',
        'Build confidence',
        'Understand myself',
        'Feel happier',
      ],
    },
  ];

  bool get _canContinue {
    final q = _questions[_currentQuestion];
    if (q['type'] == 'radio') return _selectedOption != null;
    return true;
  }

  void _saveCurrentAnswer() {
    final q = _questions[_currentQuestion];
    final Map<String, dynamic> answer;
    if (q['type'] == 'radio') {
      answer = {
        'question': q['question'],
        'type': 'radio',
        'answer': _selectedOption,
      };
    } else {
      final labels = q['labels'] as List<String>;
      answer = {
        'question': q['question'],
        'type': 'slider',
        'answer': labels[_sliderValue.round()],
        'value': _sliderValue.round(),
      };
    }
    _answers[_currentQuestion] = answer;
  }

  void _loadAnswer(int index) {
    final saved = _answers[index];
    if (saved == null) {
      _selectedOption = null;
      _sliderValue = 0;
      return;
    }
    if (saved['type'] == 'radio') {
      _selectedOption = saved['answer'] as String?;
    } else {
      _sliderValue = (saved['value'] as int).toDouble();
    }
  }

  void _goBack() {
    if (_currentQuestion > 0) {
      setState(() {
        _currentQuestion--;
        _loadAnswer(_currentQuestion);
      });
    } else {
      Get.offNamed(AppRoutes.firstStep);
    }
  }

  Future<void> _onContinue() async {
    _saveCurrentAnswer();
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _loadAnswer(_currentQuestion);
      });
    } else {
      QuestionnaireService.instance.setAnswers(_answers.values.toList());
      final user = AuthService.instance.currentUser;
      if (user != null) {
        await UserService.instance.saveQuestionnaireAnswers(
          user.uid,
          _answers.values.toList(),
        );
        QuestionnaireService.instance.clear();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
      }
      Get.offNamed(AppRoutes.create);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentQuestion];
    final total = _questions.length;
    final progress = (_currentQuestion + 1) / total;
    final isSlider = q['type'] == 'slider';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        body: Container(
          color: AppColors.background,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _goBack,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppColors.title,
                            size: 20,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_currentQuestion + 1}/$total',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.title,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.circleBg,
                    valueColor: AlwaysStoppedAnimation(
                      AppColors.buttonBg.withValues(alpha: 0.6),
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                q['question'] as String,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.title,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        if (isSlider)
                          _buildSlider(q)
                        else
                          ...(q['options'] as List<String>).map(
                            (option) => _buildOption(option),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _canContinue ? _onContinue : null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: AppColors.buttonBg.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      child: Text(
                        _currentQuestion < _questions.length - 1
                            ? 'Continue'
                            : 'Finish',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(Map q) {
    final labels = q['labels'] as List<String>;
    final divisions = labels.length - 1;
    final activeIndex = _sliderValue.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const thumbRadius = 10.0;
            final trackWidth = constraints.maxWidth - 2 * thumbRadius;
            final fraction = divisions > 0 ? activeIndex / divisions : 0.0;
            final thumbCenter = thumbRadius + fraction * trackWidth;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.buttonBg,
                    inactiveTrackColor: AppColors.circleBg,
                    thumbColor: AppColors.buttonBg,
                    overlayColor: AppColors.buttonBg.withValues(alpha: 0.15),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: thumbRadius,
                    ),
                  ),
                  child: Slider(
                    value: _sliderValue,
                    min: 0,
                    max: divisions.toDouble(),
                    divisions: divisions,
                    onChanged: (v) => setState(() => _sliderValue = v),
                    onChangeStart: (_) => setState(() => _isSliding = true),
                    onChangeEnd: (_) => setState(() => _isSliding = false),
                  ),
                ),
                if (_isSliding)
                  Positioned(
                    top: -32,
                    left: thumbCenter - 50,
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.buttonBg,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        labels[activeIndex],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                labels.first,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitle,
                ),
              ),
              Text(
                labels.last,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOption(String option) {
    final isSelected = _selectedOption == option;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() => _selectedOption = option),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.buttonBg : AppColors.circleBg,
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? null
                : Border.all(
                    color: AppColors.subtitle.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected ? Colors.white : AppColors.subtitle,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : AppColors.title,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
