import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalUser {
  final String uid;
  final String email;
  String? displayName;

  LocalUser({required this.uid, required this.email, this.displayName});
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String _currentKey = 'current_user_session';

  LocalUser? _current;

  LocalUser? get currentUser => _current;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_currentKey);
    if (raw != null) {
      _current = _restore(raw);
    }
  }

  String _normalizeIdentifier(String identifier) =>
      identifier.trim().toLowerCase();

  String _uidForIdentifier(String identifier) {
    var hash = 0;
    for (final code in identifier.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return 'local_$hash';
  }

  /// Starts a UI-only session for the given identifier (phone/username)
  /// without persisting any account or credential data.
  Future<LocalUser> startSession(String identifier) async {
    final normalized = _normalizeIdentifier(identifier);
    final user = LocalUser(
      uid: _uidForIdentifier(normalized),
      email: normalized,
    );
    await _startSession(user);
    return user;
  }

  Future<void> _startSession(LocalUser user) async {
    _current = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _currentKey,
      jsonEncode({'uid': user.uid, 'email': user.email}),
    );
  }

  Future<void> signOut() async {
    _current = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentKey);
  }

  LocalUser? _restore(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return LocalUser(
        uid: map['uid'] as String,
        email: map['email'] as String,
      );
    } catch (_) {
      return null;
    }
  }
}