import '../../domain/models/user.dart';

/// Local session persistence used to keep the signed-in user across restarts.
///
/// Implementations must not throw on missing keys. Widgets must not access this
/// directly; only the auth repository should.
abstract interface class SessionStore {
  Future<User?> readUser();

  Future<void> writeUser(User user);

  Future<void> clear();
}

/// In-memory session store for tests and as a safe fallback.
class InMemorySessionStore implements SessionStore {
  User? _user;

  @override
  Future<User?> readUser() async => _user;

  @override
  Future<void> writeUser(User user) async {
    _user = user;
  }

  @override
  Future<void> clear() async {
    _user = null;
  }
}
