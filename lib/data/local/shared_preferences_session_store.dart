import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/user.dart';
import 'session_store.dart';

/// Persists the signed-in user's profile in shared_preferences so the session
/// survives app restarts without a network round trip.
class SharedPreferencesSessionStore implements SessionStore {
  SharedPreferencesSessionStore(this._preferences);

  final SharedPreferences _preferences;

  static const String userKey = 'auth.currentUser';

  static Future<SharedPreferencesSessionStore> create() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesSessionStore(preferences);
  }

  @override
  Future<User?> readUser() async {
    final raw = _preferences.getString(userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return _fromMap(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeUser(User user) async {
    await _preferences.setString(userKey, jsonEncode(_toMap(user)));
  }

  @override
  Future<void> clear() async {
    await _preferences.remove(userKey);
  }

  static Map<String, dynamic> _toMap(User user) {
    return {
      'id': user.id,
      'fullName': user.fullName,
      'email': user.email,
      'phoneNumber': user.phoneNumber,
      'role': user.role.name,
      'createdAt': user.createdAt.toIso8601String(),
    };
  }

  static User? _fromMap(Map<String, dynamic> map) {
    final id = map['id'] as String?;
    if (id == null || id.isEmpty) return null;

    final roleName = map['role'] as String?;
    final role = UserRole.values.firstWhere(
      (value) => value.name == roleName,
      orElse: () => UserRole.donor,
    );
    final createdAtRaw = map['createdAt'] as String?;
    final createdAt = createdAtRaw == null
        ? DateTime.fromMillisecondsSinceEpoch(0)
        : DateTime.tryParse(createdAtRaw) ??
              DateTime.fromMillisecondsSinceEpoch(0);

    return User(
      id: id,
      fullName: (map['fullName'] as String? ?? '').trim(),
      email: (map['email'] as String? ?? '').trim(),
      phoneNumber: (map['phoneNumber'] as String? ?? '').trim(),
      role: role,
      createdAt: createdAt,
    );
  }
}
