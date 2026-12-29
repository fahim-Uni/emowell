import 'package:get/get.dart';
import '../models/mood_entry.dart';
import '../services/mood_storage.dart';

class MoodController extends GetxController {
  final MoodStorage _storage = MoodStorage.instance;
  final RxList<MoodEntry> entries = <MoodEntry>[].obs;
  final RxInt selectedMood = (-1).obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      // Migrate: ensure only one entry per dateKey, delete duplicates
      final all = _storage.getAllEntries();
      final seen = <String, MoodEntry>{};
      final toDelete = <String>[];
      final box = _storage.box;
      for (final e in all) {
        final existing = seen[e.dateKey];
        if (existing == null || e.dateTime.isAfter(existing.dateTime)) {
          if (existing != null) {
            toDelete.add(existing.dateTime.toIso8601String());
          }
          seen[e.dateKey] = e;
        } else {
          toDelete.add(e.dateTime.toIso8601String());
        }
      }
      for (final key in toDelete) {
        await box.delete(key);
      }
      // Save deduplicated entries with dateKey
      for (final e in seen.values) {
        await box.put(e.dateKey, e);
      }

      entries.assignAll(seen.values.toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)));
      final today = _storage.getEntriesForDate(DateTime.now());
      if (today.isNotEmpty) {
        selectedMood.value = today.first.moodIndex;
      }
    } catch (_) {
      // storage not ready yet
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveEntry(MoodEntry entry) async {
    try {
      // Remove old entries for the same day from Hive (old + new key format)
      for (final e in entries.toList()) {
        if (e.dateKey == entry.dateKey) {
          await _storage.box.delete(e.dateTime.toIso8601String());
        }
      }
      entries.removeWhere((e) => e.dateKey == entry.dateKey);

      await _storage.saveEntry(entry);
      entries.insert(0, entry);
      selectedMood.value = entry.moodIndex;
    } catch (_) {
      // save failed
    }
  }

  List<MoodEntry> getEntriesForDate(DateTime date) {
    return _storage.getEntriesForDate(date);
  }

  List<MoodEntry> getEntriesForWeek(DateTime weekStart) {
    return _storage.getEntriesForWeek(weekStart);
  }

  List<MoodEntry> getEntriesForMonth(int year, int month) {
    return _storage.getEntriesForMonth(year, month);
  }

  List<MoodEntry> getEntriesForYear(int year) {
    return _storage.getEntriesForYear(year);
  }
}
