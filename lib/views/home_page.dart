import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../controllers/mood_controller.dart';
import '../widgets/shimmer_loading.dart';
import '../services/breathing_storage.dart' as exercise_storage;
import '../services/user_service.dart';
import '../services/auth_service.dart';
import 'mood_gauge_screen.dart';
import 'breathing_exercise_flow.dart';
import 'chat_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MoodController _moodController = Get.put(MoodController());
  bool _breathingDone = false;
  bool _yogaDone = false;
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _onRefresh() async {
    setState(() => _refreshKey++);
    await _loadStatus();
  }

  Future<void> _loadStatus() async {
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final b = await exercise_storage.ExerciseStorage.instance.isCompleted(
      'breathing',
      dateKey,
    );
    final y = await exercise_storage.ExerciseStorage.instance.isCompleted(
      'yoga',
      dateKey,
    );
    if (mounted)
      setState(() {
        _breathingDone = b;
        _yogaDone = y;
      });
  }

  Future<void> _openMoodGauge() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => MoodGaugeScreen(
          initialIndex: _moodController.selectedMood.value < 0
              ? 3
              : _moodController.selectedMood.value,
        ),
      ),
    );
    if (result != null) {
      final entry = MoodEntry(
        dateTime: DateTime.now(),
        moodIndex: result['moodIndex'] as int,
        reasons: List<String>.from(result['reasons'] as List),
        feelings: List<String>.from(result['feelings'] as List),
        note: result['note'] as String,
      );
      await _moodController.saveEntry(entry);
    }
  }

  Future<void> _openBreathingExercise() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BreathingExerciseFlow()),
    );
    _loadStatus();
  }

  Future<void> _openYogaExercise() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BreathingExerciseFlow(
          exerciseName: 'Yoga Flow',
          type: ExerciseType.yoga,
          initialMinutes: 2,
          minMinutes: 2,
          maxMinutes: 5,
        ),
      ),
    );
    _loadStatus();
  }

  final List<_Plan> _plans = const [
    _Plan('Breathing', 'Deep Breath Dynamics', '2 - 5 mins', Icons.air_rounded),
    _Plan('Yoga', 'Yoga Flow', '2 - 5 mins', Icons.self_improvement),
  ];

  Widget _buildShimmerMoodAndPlans() {
    return Column(
      children: const [
        SizedBox(height: 12),
        ShimmerMoodSelector(),
        SizedBox(height: 28),
        ShimmerPlanTile(),
        SizedBox(height: 12),
        ShimmerPlanTile(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: AppColors.background,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _AppBar()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Greeting(key: ValueKey(_refreshKey)),
                        const SizedBox(height: 12),
                        _ChatPromo(),
                      ],
                    ),
                  ),
                ),
                Obx(() {
                  if (_moodController.isLoading.value) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: _buildShimmerMoodAndPlans(),
                      ),
                    );
                  }
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GestureDetector(
                        onTap: _openMoodGauge,
                        child: _MoodSelector(
                          selectedIndex: _moodController.selectedMood.value,
                        ),
                      ),
                    ),
                  );
                }),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                    child: Text(
                      'Your plans for today (${(_breathingDone ? 1 : 0) + (_yogaDone ? 1 : 0)}/${_plans.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.title,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _PlanTile(
                        plan: _plans[index],
                        isLast: index == _plans.length - 1,
                        isCompleted: index == 0 ? _breathingDone : _yogaDone,
                        onTap: index == 0
                            ? _openBreathingExercise
                            : _openYogaExercise,
                      ),
                      childCount: _plans.length,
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
}

// -----------------------------------------------------------------------
// App Bar
// -----------------------------------------------------------------------
class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child:
                const Icon(Icons.spa_rounded, color: AppColors.buttonBg, size: 28),
          ),
          const Text(
            'Home',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.title,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Greeting
// -----------------------------------------------------------------------
class _Greeting extends StatefulWidget {
  const _Greeting({super.key});

  @override
  State<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends State<_Greeting> {
  String _nickname = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final profile = await UserService.instance.getUserProfile(user.uid);
    if (profile != null && mounted) {
      final name =
          profile['nickname'] as String? ?? profile['name'] as String? ?? '';
      setState(() {
        _nickname = name;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.withValues(alpha: 0.15),
          highlightColor: Colors.grey.withValues(alpha: 0.35),
          child: Container(
            width: 160,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
    }
    if (_nickname.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'Hi, User!',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.title,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        'Hi, $_nickname!',
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.title,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Chat Promo
// -----------------------------------------------------------------------
class _ChatPromo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.buttonBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Talk to Emowell',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "What's on your mind?",
            style: TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                "Let's talk",
                style: TextStyle(
                  color: AppColors.buttonBg,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Mood Selector
// -----------------------------------------------------------------------
const int _moodCount = 5;

class _MoodSelector extends StatelessWidget {
  final int selectedIndex;

  const _MoodSelector({required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedIndex >= 0 && selectedIndex < _moodCount;
    final selectedLevel = hasSelection ? moodFromIndex(selectedIndex) : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.circleLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'How do you feel today?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.title,
            ),
          ),
          if (hasSelection) ...[
            const SizedBox(height: 16),
            Icon(selectedLevel!.icon, color: selectedLevel.color, size: 80),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_moodCount, (i) {
              final level = moodFromIndex(i);
              final selected = selectedIndex == i;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: selected ? 50 : 42,
                height: selected ? 50 : 42,
                decoration: BoxDecoration(
                  color: selected
                      ? level.color
                      : level.color.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: null,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: level.color.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  level.icon,
                  color: Colors.white,
                  size: selected ? 28 : 20,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Plan Model
// -----------------------------------------------------------------------
class _Plan {
  final String category;
  final String title;
  final String subtitle;
  final IconData icon;

  const _Plan(this.category, this.title, this.subtitle, this.icon);
}

// -----------------------------------------------------------------------
// Plan Tile (timeline item)
// -----------------------------------------------------------------------
class _PlanTile extends StatelessWidget {
  final _Plan plan;
  final bool isLast;
  final bool isCompleted;
  final VoidCallback? onTap;

  const _PlanTile({
    required this.plan,
    required this.isLast,
    this.isCompleted = false,
    this.onTap,
  });

  Color get _iconColor {
    switch (plan.category) {
      case 'Meditation':
        return const Color(0xFF8FAE6B);
      case 'Articles':
        return const Color(0xFF7AA88A);
      case 'Breathing':
        return const Color(0xFF6B9AC4);
      case 'Smart Journal':
        return const Color(0xFFD08FAE);
      default:
        return AppColors.buttonBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.buttonBg
                          : AppColors.buttonBg,
                      width: 2,
                    ),
                    color: isCompleted
                        ? AppColors.buttonBg
                        : AppColors.circleLight,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 12)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: SizedBox(
                      width: 2,
                      child: CustomPaint(
                        painter: _DashedLinePainter(color: AppColors.buttonBg),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.circleLight,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.category,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.buttonBg,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plan.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.title,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plan.subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.subtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _iconColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(plan.icon, color: _iconColor, size: 30),
                      ),
                    ],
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

// -----------------------------------------------------------------------
// Dashed Line Painter
// -----------------------------------------------------------------------
class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dashHeight = 4.0;
    const dashSpace = 4.0;
    double startY = 0;
    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
