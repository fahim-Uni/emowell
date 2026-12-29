import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../services/breathing_storage.dart' as exercise_storage;
import '../controllers/mood_controller.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';

enum ExerciseType { breathing, yoga }

class BreathingExerciseFlow extends StatefulWidget {
  final String exerciseName;
  final int initialMinutes;
  final int minMinutes;
  final int maxMinutes;
  final ExerciseType type;

  const BreathingExerciseFlow({
    super.key,
    this.exerciseName = 'Deep Breath Dynamics',
    this.initialMinutes = 2,
    this.minMinutes = 2,
    this.maxMinutes = 5,
    this.type = ExerciseType.breathing,
  });

  @override
  State<BreathingExerciseFlow> createState() => _BreathingExerciseFlowState();
}

enum _Stage { details, session, completing, completed }

class _BreathingExerciseFlowState extends State<BreathingExerciseFlow>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  _Stage _stage = _Stage.details;
  late int _selectedMinutes = widget.initialMinutes;
  int? _selectedMood;

  late int _totalSeconds;
  int _elapsedSeconds = 0;
  Timer? _timer;
  bool _isPlaying = true;
  bool _soundOn = true;
  bool _vibrateOn = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _celebrationPlayer = AudioPlayer();
  StreamSubscription? _celebrationSub;
  bool _celebrationDone = false;

  static const int _inhaleSeconds = 4;
  static const int _holdSeconds = 4;
  static const int _exhaleSeconds = 6;
  static const int _cycleLength =
      _inhaleSeconds + _holdSeconds + _exhaleSeconds;

  static const int _yogaPoseCount = 8;

  int get _yogaPoseIndex {
    if (_totalSeconds <= 0) return 0;
    final poseDuration = _totalSeconds ~/ _yogaPoseCount;
    if (poseDuration <= 0) return 0;
    final index = _elapsedSeconds ~/ poseDuration;
    if (index >= _yogaPoseCount) return _yogaPoseCount - 1;
    return index;
  }

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopAudio();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _pulseController.dispose();
    _stopAudio();
    _celebrationSub?.cancel();
    _audioPlayer.dispose();
    _celebrationPlayer.dispose();
    super.dispose();
  }

  int get _posInCycle => _elapsedSeconds % _cycleLength;

  String get _phaseLabel {
    final p = _posInCycle;
    if (p < _inhaleSeconds) return 'Inhale';
    if (p < _inhaleSeconds + _holdSeconds) return 'Hold';
    return 'Exhale';
  }

  String get _phaseIcon {
    switch (_phaseLabel) {
      case 'Inhale':
        return 'assets/images/breath_inhale.png';
      case 'Hold':
        return 'assets/images/breath_hold.png';
      default:
        return 'assets/images/breath_exhale.png';
    }
  }

  void _startSession(int minutes) {
    setState(() {
      _selectedMinutes = minutes;
      _totalSeconds = minutes * 60;
      _elapsedSeconds = 0;
      _isPlaying = true;
      _stage = _Stage.session;
    });
    if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
    _startTimer();
    _startAudio();
  }

  Future<void> _startAudio() async {
    if (!_soundOn) return;
    final src = widget.type == ExerciseType.yoga
        ? 'audio/sigmamusicart-meditation-relax-yoga-music-381876.mp3'
        : 'audio/breathing_audio.mp3';
    await _audioPlayer.setSource(AssetSource(src));
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.resume();
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_isPlaying) return;
      setState(() => _elapsedSeconds++);
      if (_elapsedSeconds >= _totalSeconds) {
        t.cancel();
        _stopAudio();
        _saveCompletion();
        setState(() => _stage = _Stage.completing);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _playCelebrationSound();
            setState(() {
              _stage = _Stage.completed;
            });
          }
        });
      }
    });
  }

  Future<void> _saveCompletion() async {
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final type = widget.type == ExerciseType.yoga ? 'yoga' : 'breathing';
    await exercise_storage.ExerciseStorage.instance.markCompleted(
      type,
      dateKey,
    );
  }

  void _togglePlayPause() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _pulseController.repeat(reverse: true);
      _audioPlayer.resume();
    } else {
      _pulseController.stop();
      _audioPlayer.pause();
    }
    if (_vibrateOn) HapticFeedback.selectionClick();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _pickCustomMinutes() async {
    double temp = _selectedMinutes.toDouble().clamp(1, 30);
    final result = await showModalBottomSheet<int>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Custom duration',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '${temp.round()} min',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Slider(
                  value: temp,
                  min: 1,
                  max: 30,
                  divisions: 29,
                  activeColor: AppColors.buttonBg,
                  onChanged: (v) => setSheetState(() => temp = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonBg,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx, temp.round()),
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null) setState(() => _selectedMinutes = result);
  }

  Future<void> _playCelebrationSound() async {
    _celebrationDone = false;
    _celebrationSub?.cancel();
    _celebrationSub = _celebrationPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _celebrationDone = true);
    });
    await _celebrationPlayer.setSource(
      AssetSource('audio/freesound_community-gewonnen2-7000 (1).mp3'),
    );
    await _celebrationPlayer.setVolume(0.7);
    await _celebrationPlayer.resume();
  }

  Future<void> _stopCelebrationSound() async {
    await _celebrationPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _Stage.details:
        return _DetailsScreen(
          exerciseName: widget.exerciseName,
          minMinutes: widget.minMinutes,
          maxMinutes: widget.maxMinutes,
          selectedMinutes: _selectedMinutes,
          onSelectMinutes: (m) => setState(() => _selectedMinutes = m),
          onCustom: _pickCustomMinutes,
          onStart: () => _startSession(_selectedMinutes),
          onBack: () => Navigator.of(context).maybePop(),
        );
      case _Stage.session:
        final remaining = _totalSeconds - _elapsedSeconds;
        final isYoga = widget.type == ExerciseType.yoga;
        return _SessionScreen(
          progress: (_elapsedSeconds / _totalSeconds).clamp(0.0, 1.0),
          timeLabel: _formatTime(remaining),
          phaseLabel: isYoga ? 'Hold this pose' : _phaseLabel,
          centerWidget: isYoga
              ? _YogaCenterWidget(poseIndex: _yogaPoseIndex)
              : null,
          isYoga: isYoga,
          phaseIcon: _phaseIcon,
          pulseController: _pulseController,
          isPlaying: _isPlaying,
          soundOn: _soundOn,
          vibrateOn: _vibrateOn,
          onClose: () => Navigator.of(context).maybePop(),
          onTogglePlay: _togglePlayPause,
          onToggleSound: () {
            setState(() => _soundOn = !_soundOn);
            if (_soundOn) {
              _startAudio();
            } else {
              _stopAudio();
            }
          },
          onToggleVibrate: () => setState(() => _vibrateOn = !_vibrateOn),
        );
      case _Stage.completing:
        return const _CompletingScreen();
      case _Stage.completed:
        return _CompletedScreen(
          showConfetti: !_celebrationDone,
          exerciseName: widget.exerciseName,
          minutes: _selectedMinutes,
          selectedMood: _selectedMood,
          onSelectMood: (i) {
            setState(() => _selectedMood = i);
            HapticFeedback.selectionClick();
          },
          onRepeat: () {
            _stopCelebrationSound();
            _startSession(_selectedMinutes);
          },
          onDone: () {
            _stopCelebrationSound();
            if (_selectedMood != null) {
              Get.find<MoodController>().saveEntry(
                MoodEntry(
                  dateTime: DateTime.now(),
                  moodIndex: _selectedMood!,
                  reasons: [],
                  feelings: [],
                  note: 'After ${widget.exerciseName}',
                ),
              );
            }
            Navigator.of(context).maybePop();
          },
        );
    }
  }
}

class _CompletingScreen extends StatefulWidget {
  const _CompletingScreen();

  @override
  State<_CompletingScreen> createState() => _CompletingScreenState();
}

class _CompletingScreenState extends State<_CompletingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.circleLight,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.buttonBg.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      size: 56,
                      color: AppColors.buttonBg,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Well Done!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.title,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Preparing your results...',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.subtitle,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation(AppColors.buttonBg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailsScreen extends StatelessWidget {
  final String exerciseName;
  final int minMinutes;
  final int maxMinutes;
  final int selectedMinutes;
  final ValueChanged<int> onSelectMinutes;
  final VoidCallback onCustom;
  final VoidCallback onStart;
  final VoidCallback onBack;

  const _DetailsScreen({
    required this.exerciseName,
    required this.minMinutes,
    required this.maxMinutes,
    required this.selectedMinutes,
    required this.onSelectMinutes,
    required this.onCustom,
    required this.onStart,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final presets = [
      2,
      3,
      4,
      5,
    ].where((m) => m >= minMinutes && m <= maxMinutes).toList();
    final isCustomSelected = !presets.contains(selectedMinutes);

    return Scaffold(
      backgroundColor: AppColors.circleLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.title),
                    onPressed: onBack,
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Icon(
              Icons.self_improvement,
              size: 140,
              color: AppColors.buttonBg.withOpacity(0.85),
            ),
            const SizedBox(height: 24),
            Text(
              exerciseName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.title,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$minMinutes - $maxMinutes mins',
              style: const TextStyle(fontSize: 15, color: AppColors.subtitle),
            ),
            const Spacer(),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in presets)
                  _DurationChip(
                    label: '$m mins',
                    selected: selectedMinutes == m && !isCustomSelected,
                    onTap: () => onSelectMinutes(m),
                  ),
                _DurationChip(
                  label: 'Custom',
                  icon: Icons.edit_outlined,
                  selected: isCustomSelected,
                  onTap: onCustom,
                ),
              ],
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBg,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: onStart,
                  child: const Text(
                    'Start',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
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

class _DurationChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.buttonBg : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.buttonBg : const Color(0xFFE1E1E6),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.title,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.title,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionScreen extends StatelessWidget {
  final double progress;
  final String timeLabel;
  final String phaseLabel;
  final String phaseIcon;
  final Widget? centerWidget;
  final bool isYoga;
  final AnimationController pulseController;
  final bool isPlaying;
  final bool soundOn;
  final bool vibrateOn;
  final VoidCallback onClose;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleSound;
  final VoidCallback onToggleVibrate;

  const _SessionScreen({
    required this.progress,
    required this.timeLabel,
    required this.phaseLabel,
    required this.phaseIcon,
    this.centerWidget,
    this.isYoga = false,
    required this.pulseController,
    required this.isPlaying,
    required this.soundOn,
    required this.vibrateOn,
    required this.onClose,
    required this.onTogglePlay,
    required this.onToggleSound,
    required this.onToggleVibrate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClose,
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor:
                            AppColors.buttonBg.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.buttonBg,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    timeLabel,
                    style: const TextStyle(
                      color: AppColors.title,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: isYoga
                    ? centerWidget ?? const SizedBox()
                    : AnimatedBuilder(
                        animation: pulseController,
                        builder: (context, _) {
                          final t = pulseController.value;
                          final scale = 1.0 + t * 0.12;
                          return SizedBox(
                            width: 300,
                            height: 300,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: scale * 1.35,
                                  child: _ring(0.10),
                                ),
                                Transform.scale(
                                  scale: scale * 1.18,
                                  child: _ring(0.18),
                                ),
                                Transform.scale(
                                  scale: scale,
                                  child: _ring(0.30),
                                ),
                                Container(
                                  width: 140,
                                  height: 140,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppColors.buttonBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child:
                                      centerWidget ??
                                      ClipOval(
                                        child: Image.asset(
                                          phaseIcon,
                                          width: double.infinity,
                                          height: double.infinity,
                                          color: Colors.white,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
            Text(
              phaseLabel,
              style: const TextStyle(
                color: AppColors.title,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundIconButton(
                    icon: vibrateOn ? Icons.vibration : Icons.mobile_off,
                    onTap: onToggleVibrate,
                    light: true,
                  ),
                  const SizedBox(width: 20),
                  _RoundIconButton(
                    icon: isPlaying ? Icons.pause : Icons.play_arrow,
                    onTap: onTogglePlay,
                    large: true,
                    light: true,
                  ),
                  const SizedBox(width: 20),
                  _RoundIconButton(
                    icon: soundOn ? Icons.volume_up : Icons.volume_off,
                    onTap: onToggleSound,
                    light: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double opacity) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.buttonBg.withOpacity(opacity),
      ),
    );
  }
}

class _YogaCenterWidget extends StatelessWidget {
  final int poseIndex;

  const _YogaCenterWidget({required this.poseIndex});

  static const _poses = [
    _YogaPose(
      'Mountain Pose',
      'assets/images/mountain_pose_tadasana-removebg-preview.png',
    ),
    _YogaPose(
      'Prayer Pose',
      'assets/images/prayer_pose_anjali_mudra-removebg-preview.png',
    ),
    _YogaPose(
      'Raised Arms',
      'assets/images/raised_arms_pose_urdhva_hastasana-removebg-preview.png',
    ),
    _YogaPose(
      'Standing Forward Bend',
      'assets/images/standing_forward_bend_uttanasana-removebg-preview.png',
    ),
    _YogaPose(
      'Tree Pose',
      'assets/images/tree_pose_vrikshasana-removebg-preview.png',
    ),
    _YogaPose(
      'Low Lunge',
      'assets/images/low_lunge_anjaneyasana-removebg-preview.png',
    ),
    _YogaPose(
      'Cobra Pose',
      'assets/images/cobra_pose_bhujangasana-removebg-preview.png',
    ),
    _YogaPose(
      'Upward Dog',
      'assets/images/upward_facing_dog_urdhva_mukha_svanasana-removebg-preview.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pose = _poses[poseIndex % _poses.length];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 240,
          height: 240,
          child: Image.asset(pose.image, fit: BoxFit.contain),
        ),
        const SizedBox(height: 20),
        Text(
          pose.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.title,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _YogaPose {
  final String name;
  final String image;
  const _YogaPose(this.name, this.image);
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool large;
  final bool light;

  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.large = false,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = large ? 64.0 : 52.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: light
              ? AppColors.buttonBg.withValues(alpha: 0.15)
              : Colors.white24,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: light ? AppColors.buttonBg : Colors.white,
          size: large ? 30 : 22,
        ),
      ),
    );
  }
}

class _CompletedScreen extends StatefulWidget {
  final bool showConfetti;
  final String exerciseName;
  final int minutes;
  final int? selectedMood;
  final ValueChanged<int> onSelectMood;
  final VoidCallback onRepeat;
  final VoidCallback onDone;

  const _CompletedScreen({
    required this.showConfetti,
    required this.exerciseName,
    required this.minutes,
    required this.selectedMood,
    required this.onSelectMood,
    required this.onRepeat,
    required this.onDone,
  });

  @override
  State<_CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<_CompletedScreen>
    with TickerProviderStateMixin {
  late final AnimationController _confettiController;

  static const _confettiColors = [
    Color(0xFFE0524B),
    Color(0xFFE8973A),
    Color(0xFF4B9B4B),
    Color(0xFF5B8FD6),
    Color(0xFFD65B8F),
  ];

  static const _confettiBasePositions = <Offset>[
    Offset(5, 10), Offset(45, 15), Offset(85, 20), Offset(125, 10),
    Offset(165, 25), Offset(205, 15), Offset(245, 30), Offset(285, 10),
    Offset(325, 25), Offset(365, 20), Offset(25, 50), Offset(65, 60),
    Offset(105, 45), Offset(145, 70), Offset(185, 55), Offset(225, 65),
    Offset(265, 40), Offset(305, 75), Offset(345, 50), Offset(385, 60),
    Offset(15, 100), Offset(55, 110), Offset(95, 90), Offset(135, 120),
    Offset(175, 105), Offset(215, 95), Offset(255, 115), Offset(295, 85),
    Offset(335, 110), Offset(375, 100), Offset(5, 150), Offset(45, 140),
    Offset(85, 160), Offset(125, 135), Offset(165, 155), Offset(205, 145),
    Offset(245, 130), Offset(285, 165), Offset(325, 140), Offset(365, 155),
    Offset(25, 200), Offset(65, 190), Offset(105, 210), Offset(145, 185),
    Offset(185, 205), Offset(225, 195), Offset(265, 180), Offset(305, 215),
    Offset(345, 190), Offset(385, 210), Offset(15, 250), Offset(55, 240),
    Offset(95, 260), Offset(135, 235), Offset(175, 255), Offset(215, 245),
    Offset(255, 230), Offset(295, 265), Offset(335, 240), Offset(375, 255),
    Offset(5, 300), Offset(45, 290), Offset(85, 310), Offset(125, 285),
    Offset(165, 305), Offset(205, 295), Offset(245, 280), Offset(285, 315),
    Offset(325, 290), Offset(365, 310), Offset(25, 350), Offset(65, 340),
    Offset(105, 360), Offset(145, 335), Offset(185, 355), Offset(225, 345),
    Offset(265, 330), Offset(305, 365), Offset(345, 340), Offset(385, 360),
    Offset(15, 400), Offset(55, 390), Offset(95, 410), Offset(135, 385),
    Offset(175, 405), Offset(215, 395), Offset(255, 380), Offset(295, 415),
    Offset(335, 390), Offset(375, 410), Offset(5, 450), Offset(45, 440),
    Offset(85, 460), Offset(125, 435), Offset(165, 455), Offset(205, 445),
    Offset(245, 430), Offset(285, 465), Offset(325, 440), Offset(365, 460),
    Offset(25, 500), Offset(65, 490), Offset(105, 510), Offset(145, 485),
    Offset(185, 505), Offset(225, 495), Offset(265, 480), Offset(305, 515),
    Offset(345, 490), Offset(385, 510),
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void didUpdateWidget(_CompletedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.showConfetti && _confettiController.isAnimating) {
      _confettiController.stop();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.circleLight,
      body: SafeArea(
        child: Stack(
          children: [
            if (widget.showConfetti)
              AnimatedBuilder(
                animation: _confettiController,
              builder: (context, _) {
                return Stack(
                  children: _buildAnimatedConfetti(),
                );
              },
            ),
            Column(
              children: [
                const SizedBox(height: 24),
                const Text(
                  "You've just finished:",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.title,
                  ),
                ),
                const SizedBox(height: 16),
                Icon(
                  Icons.self_improvement,
                  size: 140,
                  color: AppColors.buttonBg.withOpacity(0.85),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.exerciseName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.title,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.minutes} mins',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.subtitle,
                  ),
                ),
                const Spacer(),
                const Text(
                  'How do you feel?',
                  style: TextStyle(fontSize: 16, color: AppColors.title),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final level = moodFromIndex(i);
                    final selected = widget.selectedMood == i;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        onTap: () => widget.onSelectMood(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: selected ? 56 : 48,
                          height: selected ? 56 : 48,
                          decoration: BoxDecoration(
                            color: level.color,
                            shape: BoxShape.circle,
                            border: null,
                          ),
                          child: Icon(
                            level.icon,
                            color: Colors.white,
                            size: selected ? 28 : 24,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.title,
                            side: const BorderSide(color: Colors.transparent),
                            backgroundColor: const Color(0xFFF1F3EA),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: widget.onRepeat,
                          child: const Text(
                            'Repeat',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonBg,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: widget.onDone,
                          child: const Text(
                            "I'm Done Now",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnimatedConfetti() {
    final t = _confettiController.value;
    return List.generate(_confettiBasePositions.length, (i) {
      final base = _confettiBasePositions[i];
      final phase = i * 0.8;
      final speed = 0.5 + (i % 3) * 0.25;

      final dx = base.dx + 40 * _sin(t * speed * 6.28 + phase);
      final dy = base.dy + 120 * _sin(t * speed * 4.18 + phase + 1.2);
      final rotation = t * 6.28 * speed + phase;

      return Positioned(
        left: dx,
        top: dy,
        child: Transform.rotate(
          angle: rotation,
          child: Container(
            width: 8 + (i % 3) * 3,
            height: 14 + (i % 2) * 4,
            decoration: BoxDecoration(
              color: _confettiColors[i % _confettiColors.length],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
    });
  }

  double _sin(double x) => sin(x);
}
