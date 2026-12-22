// ignore_for_file: prefer_initializing_formals
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../domain/models/enums.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../local/session_store.dart';

/// Firebase-backed [AuthRepository].
///
/// Firebase Auth owns credentials and the server-side session. The app stores
/// the signed-in uid in a [SessionStore] so the router can resolve the session
/// after a restart without a network round trip. The Firestore `users/{uid}`
/// document is the source of the app-level [User] profile.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository({
    required fb.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required SessionStore sessionStore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore,
        _sessionStore = sessionStore;

  final fb.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SessionStore _sessionStore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<User?> get currentUser async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      final user = await _loadUser(firebaseUser.uid);
      if (user != null) {
        await _sessionStore.writeUser(user);
        return user;
      }
      // Signed in at Firebase but profile missing/unreadable: fall back to a
      // cached profile for the same uid (offline restart).
      final stored = await _sessionStore.readUser();
      if (stored != null && stored.id == firebaseUser.uid) return stored;
      return null;
    }

    // No Firebase SDK user (e.g. offline restart before Firebase restores).
    // Trust the locally persisted session; signOut() is the only path that
    // clears it, so its presence means the user is still signed in.
    return _sessionStore.readUser();
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw StateError('Sign in failed. Please try again.');
      }
      final user = await _loadUser(uid);
      if (user == null) {
        await _firebaseAuth.signOut();
        throw StateError('Account profile not found. Please register again.');
      }
      await _sessionStore.writeUser(user);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw StateError(messageForAuthException(e, isSignIn: true));
    } on FirebaseException {
      throw StateError('Could not reach the server. Check your connection.');
    }
  }

  @override
  Future<User> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required UserRole role,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw StateError('Registration failed. Please try again.');
      }

      final user = User(
        id: firebaseUser.uid,
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        phoneNumber: phoneNumber.trim(),
        role: role,
        createdAt: DateTime.now(),
      );

      await _users.doc(user.id).set(_userToMap(user));
      await _sessionStore.writeUser(user);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw StateError(messageForAuthException(e, isSignIn: false));
    } on FirebaseException {
      // Avoid leaving an auth account without a profile doc.
      final current = _firebaseAuth.currentUser;
      if (current != null) {
        await current.delete().catchError((_) {});
        await _firebaseAuth.signOut().catchError((_) {});
      }
      throw StateError('Could not save your profile. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } finally {
      await _sessionStore.clear();
    }
  }

  Future<User?> _loadUser(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return _userFromMap(uid, data);
    } on FirebaseException {
      // Offline restart: if we can't fetch the profile, use the cached profile
      // when the uid matches the persisted session.
      final stored = await _sessionStore.readUser();
      if (stored != null && stored.id == uid) return stored;
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser != null && firebaseUser.uid == uid) {
        return _fallbackUser(firebaseUser);
      }
      return null;
    }
  }

  User _fallbackUser(fb.User firebaseUser) {
    return User(
      id: firebaseUser.uid,
      fullName: firebaseUser.displayName?.trim().isNotEmpty == true
          ? firebaseUser.displayName!.trim()
          : 'Donor',
      email: firebaseUser.email ?? '',
      phoneNumber: firebaseUser.phoneNumber ?? '',
      role: UserRole.donor,
      createdAt: DateTime.now(),
    );
  }

  static Map<String, dynamic> _userToMap(User user) {
    return {
      'id': user.id,
      'fullName': user.fullName,
      'email': user.email,
      'phoneNumber': user.phoneNumber,
      'role': user.role.name,
      'createdAt': Timestamp.fromDate(user.createdAt),
    };
  }

  static User _userFromMap(String id, Map<String, dynamic> data) {
    final roleName = data['role'] as String?;
    final role = UserRole.values.firstWhere(
      (value) => value.name == roleName,
      orElse: () => UserRole.donor,
    );
    final createdAtRaw = data['createdAt'];
    final createdAt = createdAtRaw is Timestamp
        ? createdAtRaw.toDate()
        : DateTime.now();

    return User(
      id: id,
      fullName: (data['fullName'] as String? ?? '').trim(),
      email: (data['email'] as String? ?? '').trim(),
      phoneNumber: (data['phoneNumber'] as String? ?? '').trim(),
      role: role,
      createdAt: createdAt,
    );
  }

  static String messageForAuthException(
    fb.FirebaseAuthException e, {
    required bool isSignIn,
  }) {
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return isSignIn
            ? 'Incorrect email or password.'
            : 'Could not create account. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      case 'operation-not-allowed':
        return 'Email sign-in is not available right now.';
      default:
        return isSignIn
            ? 'Could not sign in. Please try again.'
            : 'Could not create account. Please try again.';
    }
  }
}
