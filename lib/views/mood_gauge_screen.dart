import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/mood_level.dart';
import 'reason_feeling_screen.dart';
import 'note_screen.dart';

const int _moodCount = 5;

class MoodGaugeScreen extends StatefulWidget {
  final int initialIndex;
  const MoodGaugeScreen({super.key, this.initialIndex = 3});

  @override
  State<MoodGaugeScreen> createState() => _MoodGaugeScreenState();
}

class _MoodGaugeScreenState extends State<MoodGaugeScreen>
    with SingleTickerProviderStateMixin {
  static const double _segmentWidth = pi / 5;

  late int _moodIndex = widget.initialIndex;
  late double _currentTheta = _thetaForIndex(_moodIndex);

  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(() {
        if (_snapAnimation != null) {
          setState(() {
            _currentTheta = _snapAnimation!.value;
            _moodIndex = _indexForTheta(_currentTheta);
          });
        }
      });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  static double _thetaForIndex(int index) =>
      pi + (index + 0.5) * _segmentWidth;

  static int _indexForTheta(double theta) {
    final clamped = theta.clamp(pi, 2 * pi);
    int idx = ((clamped - pi) / _segmentWidth).floor();
    return idx.clamp(0, _moodCount - 1);
  }

  void _handlePointer(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height - 30);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    double phi = atan2(dy, dx);
    if (phi > 0) phi = phi - 2 * pi;
    double theta = phi + 2 * pi;
    theta = theta.clamp(pi, 2 * pi);

    setState(() {
      _currentTheta = theta;
      _moodIndex = _indexForTheta(theta);
    });
  }

  void _snapToNearestSegment() {
    final target = _thetaForIndex(_moodIndex);
    _snapAnimation = Tween<double>(begin: _currentTheta, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutBack),
    );
    _snapController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final mood = moodFromIndex(_moodIndex);

    return Scaffold(
      backgroundColor: AppColors.circleLight,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.close, size: 26, color: Colors.black87),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'How do you feel today?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.title,
                  ),
                ),
              ),
              const SizedBox(height: 36),

              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: mood.color,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      mood.icon,
                      key: ValueKey(_moodIndex),
                      color: Colors.white,
                      size: 90,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    mood.label,
                    key: ValueKey('label_$_moodIndex'),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.title,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              Center(
                child: SizedBox(
                  width: 300,
                  height: 190,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (details) {
                      _snapController.stop();
                      _handlePointer(
                        details.localPosition,
                        const Size(300, 190),
                      );
                    },
                    onPanUpdate: (details) {
                      _handlePointer(
                        details.localPosition,
                        const Size(300, 190),
                      );
                    },
                    onPanEnd: (_) {
                      _snapToNearestSegment();
                    },
                    onTapUp: (details) {
                      _handlePointer(
                        details.localPosition,
                        const Size(300, 190),
                      );
                      _snapToNearestSegment();
                    },
                    child: CustomPaint(
                      size: const Size(300, 190),
                      painter: _GaugePainter(
                        theta: _currentTheta,
                        moodIndex: _moodIndex,
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: ElevatedButton(
                    key: ValueKey('btn_$_moodIndex'),
                    onPressed: () async {
                      if (!context.mounted) return;
                      final reasons = await Navigator.push<List<String>>(
                        context,
                        MaterialPageRoute(builder: (_) => const ReasonSelectionScreen()),
                      );
                      if (reasons == null || !context.mounted) return;
                      final feelings = await Navigator.push<List<String>>(
                        context,
                        MaterialPageRoute(builder: (_) => const FeelingSelectionScreen()),
                      );
                      if (feelings == null || !context.mounted) return;
                      final note = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(builder: (_) => NoteScreen(moodIndex: _moodIndex)),
                      );
                      if (note == null || !context.mounted) return;
                      Navigator.pop<Map<String, dynamic>>(context, {
                        'moodIndex': _moodIndex,
                        'reasons': reasons,
                        'feelings': feelings,
                        'note': note,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonBg,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'I Feel ${mood.label}!',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  ),
  ),
);
  }
}

class _GaugePainter extends CustomPainter {
  final double theta;
  final int moodIndex;
  static const double _segmentWidth = pi / 5;

  _GaugePainter({required this.theta, required this.moodIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 30);
    const outerRadius = 130.0;
    const thickness = 34.0;
    final arcRadius = outerRadius - thickness / 2;
    final rect = Rect.fromCircle(center: center, radius: arcRadius);

    for (int i = 0; i < _moodCount; i++) {
      final paint = Paint()
        ..color = moodFromIndex(i).color
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt;
      final startAngle = pi + i * _segmentWidth;
      canvas.drawArc(rect, startAngle, _segmentWidth, false, paint);
    }

    final faceRadius = arcRadius;
    for (int i = 0; i < _moodCount; i++) {
      final segTheta = pi + (i + 0.5) * _segmentWidth;
      final pos = Offset(
        center.dx + faceRadius * cos(segTheta),
        center.dy + faceRadius * sin(segTheta),
      );
      _paintFaceBadge(canvas, pos, index: i, isActive: i == moodIndex);
    }

    final needleLength = arcRadius - thickness / 2 - 14;
    final needleEnd = Offset(
      center.dx + needleLength * cos(theta),
      center.dy + needleLength * sin(theta),
    );
    final needlePaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);

    canvas.drawCircle(center, 16, Paint()..color = const Color(0xFFBDBDBD));
    canvas.drawCircle(
      center,
      16,
      Paint()
        ..color = Colors.black12
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _paintFaceBadge(Canvas canvas, Offset pos, {required int index, required bool isActive}) {
    final bgPaint = Paint()..color = moodFromIndex(index).color.withValues(alpha: 0.35);
    canvas.drawCircle(pos, isActive ? 15 : 12, bgPaint);
    if (isActive) {
      canvas.drawCircle(
        pos,
        15,
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    final dotPaint = Paint()..color = Colors.black87;
    canvas.drawCircle(pos.translate(-4, -2), 1.6, dotPaint);
    canvas.drawCircle(pos.translate(4, -2), 1.6, dotPaint);

    final mouthPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final mouthRect = Rect.fromCenter(center: pos.translate(0, 3), width: 8, height: 5);
    canvas.drawArc(mouthRect, 0, pi, false, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.theta != theta || oldDelegate.moodIndex != moodIndex;
  }
}
