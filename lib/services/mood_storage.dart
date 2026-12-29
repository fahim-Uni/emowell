import 'package:hive/hive.dart';
import '../models/mood_entry.dart';

class MoodStorage {
  static const _boxName = 'moods';
  static MoodStorage? _instance;
  Box<MoodEntry>? _box;

  MoodStorage._();

  static MoodStorage get instance {
    _instance ??= MoodStorage._();
    return _instance!;
  }

  Future<void> init() async {
    _box = await Hive.openBox<MoodEntry>(_boxName);
  }

  Future<void> clearAll() async {
    await box.clear();
  }

  Box<MoodEntry> get box {
    if (_box == null) throw StateError('MoodStorage not initialized');
    return _box!;
  }

  Future<void> saveEntry(MoodEntry entry) async {
    await box.put(entry.dateKey, entry);
  }

  List<MoodEntry> getAllEntries() {
    return box.values.toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<MoodEntry> getEntriesForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return box.values.where((e) {
      return e.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
          e.dateTime.isBefore(end);
    }).toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<MoodEntry> getEntriesForRange(DateTime start, DateTime end) {
    return box.values.where((e) {
      return e.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
          e.dateTime.isBefore(end);
    }).toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<MoodEntry> getEntriesForWeek(DateTime weekStart) {
    final end = weekStart.add(const Duration(days: 7));
    return getEntriesForRange(weekStart, end);
  }

  List<MoodEntry> getEntriesForMonth(int year, int month) {
    final start = DateTime(year, month);
    final end = DateTime(year, month + 1);
    return getEntriesForRange(start, end);
  }

  List<MoodEntry> getEntriesForYear(int year) {
    final start = DateTime(year);
    final end = DateTime(year + 1);
    return getEntriesForRange(start, end);
  }
}
