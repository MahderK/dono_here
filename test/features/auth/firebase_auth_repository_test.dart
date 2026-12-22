import 'package:dono_here/data/local/session_store.dart';
import 'package:dono_here/data/repositories/firebase_auth_repository.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirebaseAuthRepository.messageForAuthException', () {
    test('maps wrong-password to friendly message', () {
      final msg = FirebaseAuthRepository.messageForAuthException(
        fb.FirebaseAuthException(code: 'wrong-password'),
        isSignIn: true,
      );
      expect(msg, 'Incorrect email or password.');
    });

    test('maps email-already-in-use to friendly message', () {
      final msg = FirebaseAuthRepository.messageForAuthException(
        fb.FirebaseAuthException(code: 'email-already-in-use'),
        isSignIn: false,
      );
      expect(msg, 'An account with this email already exists.');
    });

    test('maps network errors to friendly message', () {
      final msg = FirebaseAuthRepository.messageForAuthException(
        fb.FirebaseAuthException(code: 'network-request-failed'),
        isSignIn: true,
      );
      expect(msg, 'Network error. Check your connection and try again.');
    });

    test('maps weak-password to friendly message', () {
      final msg = FirebaseAuthRepository.messageForAuthException(
        fb.FirebaseAuthException(code: 'weak-password'),
        isSignIn: false,
      );
      expect(msg, 'Password is too weak. Use at least 6 characters.');
    });

    test('maps unknown errors to generic safe message', () {
      final msg = FirebaseAuthRepository.messageForAuthException(
        fb.FirebaseAuthException(code: 'something-weird'),
        isSignIn: true,
      );
      expect(msg, 'Could not sign in. Please try again.');
    });
  });

  group('SessionStore contract', () {
    test('write/read/clear round trip', () async {
      final store = InMemorySessionStore();
      final user = User(
        id: 'u1',
        fullName: 'Ada',
        email: 'ada@example.com',
        phoneNumber: '0911',
        role: UserRole.requester,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      expect(await store.readUser(), isNull);
      await store.writeUser(user);
      expect((await store.readUser())?.id, 'u1');
      expect((await store.readUser())?.email, 'ada@example.com');
      await store.clear();
      expect(await store.readUser(), isNull);
    });
  });
}
