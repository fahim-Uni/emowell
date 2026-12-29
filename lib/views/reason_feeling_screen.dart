import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _GridOption {
  final String label;
  final Widget leading;
  const _GridOption({required this.label, required this.leading});
}

class ReasonSelectionScreen extends StatefulWidget {
  const ReasonSelectionScreen({super.key});

  @override
  State<ReasonSelectionScreen> createState() => _ReasonSelectionScreenState();
}

class _ReasonSelectionScreenState extends State<ReasonSelectionScreen> {
  final List<_GridOption> _options = const [
    _GridOption(label: 'Work', leading: _Emoji('💼')),
    _GridOption(label: 'School', leading: _Emoji('📚')),
    _GridOption(label: 'Family', leading: _Emoji('👨‍👩‍👧')),
    _GridOption(label: 'Partner', leading: _Emoji('💑')),
    _GridOption(label: 'Health', leading: _Emoji('🏥')),
    _GridOption(label: 'Friends', leading: _Emoji('👬')),
    _GridOption(label: 'Weather', leading: _Emoji('⛅')),
    _GridOption(label: 'Hobbies', leading: _Emoji('🎨')),
    _GridOption(label: 'Finances', leading: _Emoji('💰')),
    _GridOption(label: 'Events', leading: _Emoji('🎉')),
    _GridOption(label: 'Exercise', leading: _Emoji('🏋️')),
    _GridOption(label: 'Travel', leading: _Emoji('✈️')),
    _GridOption(label: 'Nature', leading: _Emoji('🌳')),
    _GridOption(label: 'Sleep', leading: _Emoji('😴')),
  ];

  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    return _SelectionGridScaffold(
      title: 'What is the reason that\nmakes you feel that way?',
      options: _options,
      selectedIndices: _selected,
      onToggle: (i) => setState(() {
        _selected.contains(i) ? _selected.remove(i) : _selected.add(i);
      }),
      onContinue: () {
        Navigator.pop(context, _selected.map((i) => _options[i].label).toList());
      },
    );
  }
}

class FeelingSelectionScreen extends StatefulWidget {
  const FeelingSelectionScreen({super.key});

  @override
  State<FeelingSelectionScreen> createState() => _FeelingSelectionScreenState();
}

class _FeelingSelectionScreenState extends State<FeelingSelectionScreen> {
  final List<_GridOption> _options = const [
    _GridOption(label: 'Calm', leading: _Emoji('😌')),
    _GridOption(label: 'Happy', leading: _Emoji('😊')),
    _GridOption(label: 'Relaxed', leading: _Emoji('😏')),
    _GridOption(label: 'Excited', leading: _Emoji('🤩')),
    _GridOption(label: 'Surprised', leading: _Emoji('😳')),
    _GridOption(label: 'Sad', leading: _Emoji('😔')),
    _GridOption(label: 'Stressed', leading: _Emoji('😩')),
    _GridOption(label: 'Upset', leading: _Emoji('😢')),
    _GridOption(label: 'Grateful', leading: _Emoji('🙏')),
    _GridOption(label: 'Inspired', leading: _Emoji('💡')),
    _GridOption(label: 'Motivated', leading: _Emoji('💪')),
    _GridOption(label: 'Laughing', leading: _Emoji('😄')),
    _GridOption(label: 'Nervous', leading: _Emoji('😰')),
    _GridOption(label: 'Worried', leading: _Emoji('😟')),
  ];

  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    return _SelectionGridScaffold(
      title: 'What is your exact\nfeeling?',
      options: _options,
      selectedIndices: _selected,
      onToggle: (i) => setState(() {
        _selected.contains(i) ? _selected.remove(i) : _selected.add(i);
      }),
      onContinue: () {
        Navigator.pop(context, _selected.map((i) => _options[i].label).toList());
      },
    );
  }
}

class _SelectionGridScaffold extends StatelessWidget {
  final String title;
  final List<_GridOption> options;
  final Set<int> selectedIndices;
  final ValueChanged<int> onToggle;
  final VoidCallback onContinue;

  const _SelectionGridScaffold({
    required this.title,
    required this.options,
    required this.selectedIndices,
    required this.onToggle,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.circleLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.close, color: Colors.black87),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: AppColors.title,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final isSelected = selectedIndices.contains(index);
                  return _OptionTile(
                    option: option,
                    isSelected: isSelected,
                    onTap: () => onToggle(index),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final _GridOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.buttonBg : AppColors.circleLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            option.leading,
            const SizedBox(height: 8),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.title,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Emoji extends StatelessWidget {
  final String emoji;
  const _Emoji(this.emoji);

  @override
  Widget build(BuildContext context) {
    return Text(emoji, style: const TextStyle(fontSize: 26));
  }
}
