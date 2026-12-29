import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../controllers/mood_controller.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';

class GrowthMetric {
  final String label;
  final int value;
  const GrowthMetric(this.label, this.value);
}

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  final MoodController _controller = Get.put(MoodController(), permanent: true);
  int _trackerTabIndex = 0;
  late DateTime _trackerDate;
  StreamSubscription<List<MoodEntry>>? _entriesSub;

  @override
  void initState() {
    super.initState();
    _trackerDate = DateTime.now();
    _controller.loadAll();
    _entriesSub = _controller.entries.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _entriesSub?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant InsightsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _trackerDate = DateTime.now();
    _controller.loadAll();
  }

  List<GrowthMetric> get _growthMetrics {
    final entries = _controller.entries;
    if (entries.isEmpty) {
      return const [
        GrowthMetric('Mental Health', 0),
        GrowthMetric('Growth Mindset', 0),
        GrowthMetric('Relationships', 0),
        GrowthMetric('Personal Development', 0),
        GrowthMetric('Self-awareness', 0),
        GrowthMetric('Stress Management', 0),
      ];
    }
    final avg =
        entries.fold<double>(0, (s, e) => s + e.moodIndex) / entries.length;
    final pct = ((avg / 4) * 100).round();
    return [
      GrowthMetric('Mental Health', pct),
      GrowthMetric('Growth Mindset', (pct * 0.85).round()),
      GrowthMetric('Relationships', (pct * 0.9).round()),
      GrowthMetric('Personal Development', (pct * 0.8).round()),
      GrowthMetric('Self-awareness', (pct * 0.95).round()),
      GrowthMetric('Stress Management', ((1 - avg / 4) * 100).round()),
    ];
  }

  Map<int, MoodLevel> get _weeklyMoodValues {
    final monday = _trackerDate.subtract(
      Duration(days: _trackerDate.weekday - 1),
    );
    final weekStart = DateTime(monday.year, monday.month, monday.day);
    final entries = _controller.getEntriesForWeek(weekStart);
    final map = <int, MoodLevel>{};
    for (final e in entries) {
      map[e.dateTime.month * 100 + e.dateTime.day] = moodFromIndex(e.moodIndex);
    }
    return map;
  }

  Map<int, MoodLevel> get _trackerMonthlyValues {
    final entries = _controller.getEntriesForMonth(
      _trackerDate.year,
      _trackerDate.month,
    );
    final map = <int, MoodLevel>{};
    for (final e in entries) {
      if (e.dateTime.month == _trackerDate.month &&
          e.dateTime.year == _trackerDate.year) {
        map[e.dateTime.day] = moodFromIndex(e.moodIndex);
      }
    }
    return map;
  }

  Map<int, MoodLevel> get _trackerYearlyValues {
    final entries = _controller.getEntriesForYear(_trackerDate.year);
    final byMonth = <int, List<int>>{};
    for (final e in entries) {
      byMonth.putIfAbsent(e.dateTime.month, () => []);
      byMonth[e.dateTime.month]!.add(e.moodIndex);
    }
    final map = <int, MoodLevel>{};
    for (final m in byMonth.keys) {
      final counts = <int, int>{};
      for (final idx in byMonth[m]!) {
        counts[idx] = (counts[idx] ?? 0) + 1;
      }
      var maxCount = 0;
      var modeIdx = 0;
      for (final entry in counts.entries) {
        if (entry.value > maxCount) {
          maxCount = entry.value;
          modeIdx = entry.key;
        }
      }
      map[m] = moodFromIndex(modeIdx);
    }
    return map;
  }

  String get _trackerDateLabel {
    if (_trackerTabIndex == 0) {
      final monday = _trackerDate.subtract(
        Duration(days: _trackerDate.weekday - 1),
      );
      final start = DateTime(monday.year, monday.month, monday.day);
      final end = start.add(const Duration(days: 6));
      return '${_monthName(start.month)} ${start.day} - ${_monthName(end.month)} ${end.day}, ${start.year}';
    } else if (_trackerTabIndex == 1) {
      return '${_monthName(_trackerDate.month)} ${_trackerDate.year}';
    } else {
      return _trackerDate.year.toString();
    }
  }

  void _previousTracker() {
    setState(() {
      if (_trackerTabIndex == 0) {
        _trackerDate = _trackerDate.subtract(const Duration(days: 7));
      } else if (_trackerTabIndex == 1) {
        _trackerDate = DateTime(_trackerDate.year, _trackerDate.month - 1);
      } else {
        _trackerDate = DateTime(_trackerDate.year - 1);
      }
    });
  }

  void _nextTracker() {
    setState(() {
      if (_trackerTabIndex == 0) {
        _trackerDate = _trackerDate.add(const Duration(days: 7));
      } else if (_trackerTabIndex == 1) {
        _trackerDate = DateTime(_trackerDate.year, _trackerDate.month + 1);
      } else {
        _trackerDate = DateTime(_trackerDate.year + 1);
      }
    });
  }

  MoodLevel get _currentMood {
    final idx = _controller.selectedMood.value;
    return idx >= 0 && idx < 5 ? moodFromIndex(idx) : MoodLevel.none;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _controller.isLoading.value
                  ? _buildShimmerLoading()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                      children: [
                        _buildGrowthAreaCard(),
                        const SizedBox(height: 16),
                        _buildMoodTrackerCard(),
                        const SizedBox(height: 16),
                        // _buildMoodCalendarCard(),
                        const SizedBox(height: 16),
                        _buildMoodSummaryCard(),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SizedBox.shrink(),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        _buildShimmerCard(height: 200),
        const SizedBox(height: 16),
        _buildShimmerCard(height: 180),
        const SizedBox(height: 16),
        _buildShimmerCard(height: 140),
      ],
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.withValues(alpha: 0.15),
      highlightColor: Colors.grey.withValues(alpha: 0.35),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Icon(Icons.eco_rounded, color: AppColors.buttonBg, size: 26),
          const Expanded(
            child: Center(
              child: Text(
                'Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.title,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthAreaCard() {
    final metrics = _growthMetrics;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Growth Area',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.title,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metrics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 20,
              crossAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              return _GrowthRing(metric: metrics[index]);
            },
          ),
        ],
      ),
    );
  }

  Map<int, MoodLevel> get _filledChartValues {
    if (_trackerTabIndex == 0) {
      final values = _weeklyMoodValues;
      final monday = _trackerDate.subtract(
        Duration(days: _trackerDate.weekday - 1),
      );
      final weekStart = DateTime(monday.year, monday.month, monday.day);
      final filled = <int, MoodLevel>{...values};
      for (int i = 0; i < 7; i++) {
        final d = weekStart.add(Duration(days: i));
        final key = d.month * 100 + d.day;
        filled.putIfAbsent(key, () => MoodLevel.none);
      }
      return filled;
    } else if (_trackerTabIndex == 2) {
      final values = _trackerYearlyValues;
      return <int, MoodLevel>{...values}
        ..putIfAbsent(1, () => MoodLevel.none)
        ..putIfAbsent(2, () => MoodLevel.none)
        ..putIfAbsent(3, () => MoodLevel.none)
        ..putIfAbsent(4, () => MoodLevel.none)
        ..putIfAbsent(5, () => MoodLevel.none)
        ..putIfAbsent(6, () => MoodLevel.none)
        ..putIfAbsent(7, () => MoodLevel.none)
        ..putIfAbsent(8, () => MoodLevel.none)
        ..putIfAbsent(9, () => MoodLevel.none)
        ..putIfAbsent(10, () => MoodLevel.none)
        ..putIfAbsent(11, () => MoodLevel.none)
        ..putIfAbsent(12, () => MoodLevel.none);
    }
    return _trackerMonthlyValues;
  }

  Widget _buildMoodTrackerCard() {
    final values = _filledChartValues;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mood Tracker',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.title,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _trackerDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    helpText: 'Select a date',
                  );
                  if (picked != null) {
                    setState(() => _trackerDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.circleBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: AppColors.subtitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PillTabBar(
            labels: const ['Weekly', 'Monthly', 'Yearly'],
            selectedIndex: _trackerTabIndex,
            onChanged: (i) => setState(() {
              _trackerTabIndex = i;
              _trackerDate = DateTime.now();
            }),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _previousTracker,
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.subtitle,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _trackerDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    helpText: _trackerTabIndex == 0
                        ? 'Select a week'
                        : _trackerTabIndex == 1
                        ? 'Select a month'
                        : 'Select a year',
                  );
                  if (picked != null) {
                    setState(() => _trackerDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.buttonBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _trackerDateLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _nextTracker,
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_trackerTabIndex == 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _MoodCalendarGrid(
                year: _trackerDate.year,
                month: _trackerDate.month,
                moods: values,
              ),
            )
          else
            SizedBox(
              height: 160,
              child: _MoodBarChart(values: values, showEmojis: true),
            ),
        ],
      ),
    );
  }

  Widget _buildMoodSummaryCard() {
    final mood = _currentMood;
    if (mood == MoodLevel.none) {
      return _Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text(
              'No mood selected yet',
              style: TextStyle(color: AppColors.subtitle),
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final todayEntry = _controller.entries.cast<MoodEntry?>().firstWhere(
      (e) => e!.dateKey == todayKey,
      orElse: () => null,
    );

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: mood.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: mood.color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(mood.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Mood',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subtitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mood.label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.title,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (todayEntry != null) ...[
            const SizedBox(height: 14),
            if (todayEntry.reasons.isNotEmpty)
              _buildTagRow('Reasons', todayEntry.reasons),
            if (todayEntry.reasons.isNotEmpty && todayEntry.feelings.isNotEmpty)
              const SizedBox(height: 10),
            if (todayEntry.feelings.isNotEmpty)
              _buildTagRow('Exact Feeling', todayEntry.feelings),
          ],
        ],
      ),
    );
  }

  Widget _buildTagRow(String label, List<String> tags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.subtitle,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: tags
              .map(
                (tag) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.circleBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.title,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  String _monthName(int m) => _monthNames[m - 1];
}

// ---------------------------------------------------------------------------
// REUSABLE WIDGETS
// ---------------------------------------------------------------------------

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.circleLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _PillTabBar extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  const _PillTabBar({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.circleBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? AppColors.buttonBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.subtitle,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GROWTH RING
// ---------------------------------------------------------------------------
class _GrowthRing extends StatelessWidget {
  final GrowthMetric metric;
  const _GrowthRing({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: _RingPainter(percent: metric.value / 100),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${metric.value}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.title,
                    ),
                  ),
                  const Text(
                    '/100',
                    style: TextStyle(fontSize: 9, color: AppColors.subtitle),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          metric.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10.5, color: AppColors.subtitle),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  _RingPainter({required this.percent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 8) / 2;

    final trackPaint = Paint()
      ..color = AppColors.circleDark.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = AppColors.buttonBg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    const startAngle = -90 * 3.1415926535 / 180;
    final sweepAngle = 2 * 3.1415926535 * percent;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle.clamp(0.0, 2 * 3.1415926535),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent;
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

// ---------------------------------------------------------------------------
// MOOD BAR CHART — FIXED VERSION
// Axis icons (left) and bar emoji/dot (right) now use the EXACT SAME
// position formula, so they line up perfectly ("parallel").
// Bar color/emoji now match the mood's real color (same as calendar),
// not a washed-out alpha version.
// ---------------------------------------------------------------------------
class _MoodBarChart extends StatelessWidget {
  final Map<int, MoodLevel> values;
  final bool showEmojis;
  const _MoodBarChart({required this.values, this.showEmojis = true});

  // 5 levels, worst -> best doesn't matter, just keep this order consistent
  // with MoodLevel.index (0 = great ... 4 = bad), same as _SingleBar uses.
  static const List<MoodLevel> _axisLevels = [
    MoodLevel.great,
    MoodLevel.good,
    MoodLevel.okay,
    MoodLevel.low,
    MoodLevel.bad,
  ];

  // Returns the vertical CENTER y‑position for the given mood index,
  // used by both the axis icons and the bar markers so they line up.
  // Leaves 9px headroom top and bottom so the 18px icons never clip.
  static double centerYForIndex(int index, double maxHeight) {
    final padded = maxHeight - 18; // reserve 9px at top + 9px at bottom
    final fraction = index / (_axisLevels.length - 1); // 0..1
    return 9 + fraction * padded;
  }

  @override
  Widget build(BuildContext context) {
    final days = values.keys.toList()..sort();
    final bestKey = days.isEmpty
        ? null
        : days.reduce((a, b) {
            final ma = values[a] ?? MoodLevel.none;
            final mb = values[b] ?? MoodLevel.none;
            return ma.index < mb.index ? a : b;
          });
    final worstKey = days.isEmpty
        ? null
        : days.reduce((a, b) {
            final ma = values[a] ?? MoodLevel.none;
            final mb = values[b] ?? MoodLevel.none;
            return ma.index > mb.index ? a : b;
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final chartHeight = constraints.maxHeight;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- Left axis (great/good/okay/low/bad) ----
                  SizedBox(
                    width: 24,
                    height: chartHeight,
                    child: Stack(
                      children: [
                        for (int i = 0; i < _axisLevels.length; i++)
                          Positioned(
                            top: centerYForIndex(i, chartHeight) - 9,
                            left: 0,
                            right: 0,
                            child: Icon(
                              _axisLevels[i].icon,
                              color: _axisLevels[i].color,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (days.isEmpty)
                    const Expanded(child: SizedBox())
                  else ...[
                    const SizedBox(width: 8),
                    // ---- Bars ----
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final day in days)
                            Expanded(
                              child: _SingleBar(
                                mood: values[day] ?? MoodLevel.none,
                                maxHeight: chartHeight,
                                showEmoji:
                                    day == bestKey ||
                                    day == worstKey ||
                                    showEmojis,
                                isBest: day == bestKey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const SizedBox(width: 32),
            for (final key in days)
              Expanded(
                child: Text(
                  key ~/ 100 == 0 ? _monthNames[key - 1] : '${key % 100}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.subtitle,
                  ),
                ),
              ),
          ],
        ),
        if (days.isNotEmpty && days.first ~/ 100 != 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: [
                const SizedBox(width: 32),
                for (final key in days)
                  Expanded(
                    child: Text(
                      _monthNames[key ~/ 100 - 1],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.subtitle,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SingleBar extends StatelessWidget {
  final MoodLevel mood;
  final double maxHeight;
  final bool showEmoji;
  final bool isBest;
  const _SingleBar({
    required this.mood,
    required this.maxHeight,
    this.showEmoji = true,
    this.isBest = false,
  });

  @override
  Widget build(BuildContext context) {
    if (mood == MoodLevel.none) {
      return const SizedBox.shrink();
    }

    final ci = mood.index.clamp(0, 4);
    final barTop = _MoodBarChart.centerYForIndex(ci, maxHeight);
    final barHeight = (maxHeight - barTop).clamp(4.0, maxHeight);
    final barColor = isBest
        ? AppColors.buttonBg
        : AppColors.buttonBg.withValues(alpha: 0.35);

    return SizedBox(
      height: maxHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: isBest ? 24 : 20,
                height: barHeight,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          if (showEmoji)
            Positioned(
              top: _MoodBarChart.centerYForIndex(ci, maxHeight) - 11,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: mood.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(mood.icon, color: Colors.white, size: 14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MOOD CALENDAR GRID
// ---------------------------------------------------------------------------
class _MoodCalendarGrid extends StatelessWidget {
  final int year;
  final int month;
  final Map<int, MoodLevel> moods;
  const _MoodCalendarGrid({
    required this.year,
    required this.month,
    required this.moods,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingEmpty = (firstDayOfMonth.weekday - DateTime.monday) % 7;

    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: [
        const Row(
          children: [
            _WeekdayLabel('Mon'),
            _WeekdayLabel('Tue'),
            _WeekdayLabel('Wed'),
            _WeekdayLabel('Thu'),
            _WeekdayLabel('Fri'),
            _WeekdayLabel('Sat'),
            _WeekdayLabel('Sun'),
          ],
        ),
        const SizedBox(height: 8),
        for (int r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: List.generate(7, (c) {
                final cellIndex = r * 7 + c;
                final dayNum = cellIndex - leadingEmpty + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox());
                }
                final mood = moods[dayNum] ?? MoodLevel.none;
                return Expanded(
                  child: _CalendarDay(day: dayNum, mood: mood),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String label;
  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.subtitle),
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final MoodLevel mood;
  const _CalendarDay({required this.day, required this.mood});

  @override
  Widget build(BuildContext context) {
    final hasMood = mood != MoodLevel.none;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: hasMood ? mood.color : Colors.transparent,
            shape: BoxShape.circle,
            border: hasMood
                ? null
                : Border.all(color: const Color(0xFFE7E7E3), width: 1.5),
          ),
          child: Icon(
            mood.icon,
            size: 16,
            color: hasMood ? Colors.white : const Color(0xFFE7E7E3),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$day',
          style: const TextStyle(fontSize: 10, color: AppColors.subtitle),
        ),
      ],
    );
  }
}
