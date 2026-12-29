import 'package:shared_preferences/shared_preferences.dart';

class ExerciseStorage {
  static ExerciseStorage? _instance;

  ExerciseStorage._();

  static ExerciseStorage get instance {
    _instance ??= ExerciseStorage._();
    return _instance!;
  }

  String _key(String type) => 'exercise_${type}_dates';

  Future<Set<String>> _loadDates(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key(type)) ?? [];
    return list.toSet();
  }

  Future<void> _saveDates(String type, Set<String> dates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(type), dates.toList());
  }

  Future<void> markCompleted(String type, String dateKey) async {
    final dates = await _loadDates(type);
    dates.add(dateKey);
    await _saveDates(type, dates);
  }

  Future<bool> isCompleted(String type, String dateKey) async {
    final dates = await _loadDates(type);
    return dates.contains(dateKey);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in ['exercise_breathing_dates', 'exercise_yoga_dates']) {
      await prefs.remove(key);
    }
  }
}
