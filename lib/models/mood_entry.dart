import 'package:hive/hive.dart';

class MoodEntry {
  final DateTime dateTime;
  final int moodIndex;
  final List<String> reasons;
  final List<String> feelings;
  final String note;

  MoodEntry({
    required this.dateTime,
    required this.moodIndex,
    required this.reasons,
    required this.feelings,
    required this.note,
  });

  String get dateKey =>
      '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'dateTime': dateTime.toIso8601String(),
        'moodIndex': moodIndex,
        'reasons': reasons,
        'feelings': feelings,
        'note': note,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        dateTime: DateTime.parse(json['dateTime'] as String),
        moodIndex: json['moodIndex'] as int,
        reasons: List<String>.from(json['reasons'] as List),
        feelings: List<String>.from(json['feelings'] as List),
        note: json['note'] as String,
      );
}

class MoodEntryAdapter extends TypeAdapter<MoodEntry> {
  @override
  final int typeId = 0;

  @override
  MoodEntry read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return MoodEntry(
      dateTime: fields[0] as DateTime,
      moodIndex: fields[1] as int,
      reasons: (fields[2] as List).cast<String>(),
      feelings: (fields[3] as List).cast<String>(),
      note: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MoodEntry obj) {
    writer.writeByte(5);
    writer.writeByte(0);
    writer.write(obj.dateTime);
    writer.writeByte(1);
    writer.write(obj.moodIndex);
    writer.writeByte(2);
    writer.write(obj.reasons);
    writer.writeByte(3);
    writer.write(obj.feelings);
    writer.writeByte(4);
    writer.write(obj.note);
  }
}
