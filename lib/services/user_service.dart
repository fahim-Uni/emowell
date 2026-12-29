import 'package:hive/hive.dart';
import '../models/user_model.dart';

class UserService {
  UserService._();
  static final UserService instance = UserService._();

  static const String _boxName = 'user_profiles';

  Box<Map<dynamic, dynamic>>? _box;

  Future<Box<Map<dynamic, dynamic>>> _profiles() async {
    return _box ??= await Hive.openBox<Map<dynamic, dynamic>>(_boxName);
  }

  Future<void> saveUserProfile(UserModel user) async {
    if (user.uid == null) return;
    final box = await _profiles();
    await box.put(user.uid, {
      'uid': user.uid,
      'name': user.nickname ?? user.name,
      'email': user.email ?? user.name,
      'nickname': user.nickname,
      'gender': user.gender,
      'dob': user.dob,
    });
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final box = await _profiles();
    final data = box.get(uid);
    return data == null ? null : Map<String, dynamic>.from(data);
  }

  Future<bool> userExists(String uid) async {
    final box = await _profiles();
    return box.containsKey(uid);
  }

  Future<void> saveQuestionnaireAnswers(
    String uid,
    List<Map<String, dynamic>> answers,
  ) async {
    if (uid.isEmpty) return;
    final box = await _profiles();
    final data = box.get(uid) ?? <dynamic, dynamic>{};
    data['questionnaire'] = answers;
    data['questionnaireCompletedAt'] = DateTime.now().toIso8601String();
    await box.put(uid, data);
  }
}