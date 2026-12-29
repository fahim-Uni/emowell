import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/gender_model.dart';

Future<String?> showGenderBottomSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _GenderSheet(),
  );
}

class _GenderSheet extends StatefulWidget {
  const _GenderSheet();

  @override
  State<_GenderSheet> createState() => _GenderSheetState();
}

class _GenderSheetState extends State<_GenderSheet> {
  final _model = const GenderModel();
  String? _selected;
  String? _genderError;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.circleLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Center(
            child: Text(
              _model.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.title,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _model.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.subtitle,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ..._model.options.map((g) => _buildOption(g)),
          if (_genderError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _genderError!,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.red.shade400,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                if (_selected != null) {
                  Navigator.pop(context, _selected);
                } else {
                  setState(() => _genderError = 'Please select your gender');
                }
              },
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String gender) {
    final isSelected = _selected == gender;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => setState(() {
          _selected = gender;
          _genderError = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.buttonBg : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? null
                : Border.all(
                    color: Colors.grey.shade300,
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
              const SizedBox(width: 12),
              Text(
                gender,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.white : AppColors.title,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
