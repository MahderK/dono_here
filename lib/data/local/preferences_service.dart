import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight key-value storage wrapper for simple flags and settings.
///
/// Do not store large lists or domain collections here; use `LocalCacheService`
/// (Drift/SQLite) instead.
abstract interface class PreferencesService {
  bool get isSignedIn;
  Future<void> setSignedIn(bool value);

  String? get currentUserId;
  Future<void> setCurrentUserId(String? userId);

  String? get preferredLocale;
  Future<void> setPreferredLocale(String? localeCode);

  Future<void> clearSession();
}

/// `SharedPreferences`-backed implementation of [PreferencesService].
class SharedPreferencesService implements PreferencesService {
  SharedPreferencesService(this._prefs);

  static const String _keyIsSignedIn = 'session.is_signed_in';
  static const String _keyCurrentUserId = 'session.current_user_id';
  static const String _keyPreferredLocale = 'settings.preferred_locale';

  final SharedPreferences _prefs;

  @override
  bool get isSignedIn => _prefs.getBool(_keyIsSignedIn) ?? false;

  @override
  Future<void> setSignedIn(bool value) async {
    await _prefs.setBool(_keyIsSignedIn, value);
  }

  @override
  String? get currentUserId => _prefs.getString(_keyCurrentUserId);

  @override
  Future<void> setCurrentUserId(String? userId) async {
    if (userId == null) {
      await _prefs.remove(_keyCurrentUserId);
    } else {
      await _prefs.setString(_keyCurrentUserId, userId);
    }
  }

  @override
  String? get preferredLocale => _prefs.getString(_keyPreferredLocale);

  @override
  Future<void> setPreferredLocale(String? localeCode) async {
    if (localeCode == null) {
      await _prefs.remove(_keyPreferredLocale);
    } else {
      await _prefs.setString(_keyPreferredLocale, localeCode);
    }
  }

  @override
  Future<void> clearSession() async {
    await _prefs.remove(_keyIsSignedIn);
    await _prefs.remove(_keyCurrentUserId);
  }
}
