import 'package:flutter/material.dart';

enum MoodLevel { great, good, okay, low, bad, none }

extension MoodLevelStyle on MoodLevel {
  Color get color {
    switch (this) {
      case MoodLevel.great:
        return const Color(0xFF43A047);
      case MoodLevel.good:
        return const Color(0xFF8BC34A);
      case MoodLevel.okay:
        return const Color(0xFF5E7A96);
      case MoodLevel.low:
        return const Color(0xFFE9A23B);
      case MoodLevel.bad:
        return const Color(0xFFDB5B4E);
      case MoodLevel.none:
        return const Color(0xFFE7E7E3);
    }
  }

  IconData get icon {
    switch (this) {
      case MoodLevel.great:
        return Icons.sentiment_very_satisfied_rounded;
      case MoodLevel.good:
        return Icons.sentiment_satisfied_rounded;
      case MoodLevel.okay:
        return Icons.sentiment_neutral_rounded;
      case MoodLevel.low:
        return Icons.sentiment_dissatisfied_rounded;
      case MoodLevel.bad:
        return Icons.sentiment_very_dissatisfied_rounded;
      case MoodLevel.none:
        return Icons.sentiment_satisfied_outlined;
    }
  }

  String get label {
    switch (this) {
      case MoodLevel.great:
        return 'Great';
      case MoodLevel.good:
        return 'Good';
      case MoodLevel.okay:
        return 'Neutral';
      case MoodLevel.low:
        return 'Not Good';
      case MoodLevel.bad:
        return 'Very Bad';
      case MoodLevel.none:
        return '';
    }
  }
}

MoodLevel moodFromIndex(int index) {
  switch (index) {
    case 4:
      return MoodLevel.great;
    case 3:
      return MoodLevel.good;
    case 2:
      return MoodLevel.okay;
    case 1:
      return MoodLevel.low;
    case 0:
      return MoodLevel.bad;
    default:
      return MoodLevel.none;
  }
}
