import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dono_here/data/firestore/firebase_firestore_adapter.dart';
import 'package:dono_here/data/local/preferences_service.dart';
import 'package:dono_here/data/local/shared_preferences_session_store.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every call fails, as when the backend is unreachable.
class _BrokenFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
}

/// Every call fails, as when device storage is broken.
class _BrokenPreferences implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw Exception('disk error');
}

final _user = User(
  id: 'u1',
  fullName: 'Test User',
  email: 'test@example.com',
  phoneNumber: '0900000000',
  role: UserRole.donor,
  createdAt: DateTime.utc(2026, 12, 1),
);

void main() {
  group('FirebaseFirestoreAdapter', () {
    test('writes, reads and filters documents', () async {
      final adapter = FirebaseFirestoreAdapter(FakeFirebaseFirestore());
      await adapter.setDocument('requests', 'a', {'id': 'a', 'open': true});
      await adapter.setDocument('requests', 'b', {'id': 'b', 'open': false});

      expect((await adapter.getDocument('requests', 'a'))?['id'], 'a');
      expect(await adapter.getDocument('requests', 'missing'), isNull);
      final open = await adapter.queryDocuments(
        'requests',
        where: {'open': true},
      );
      expect(open.map((d) => d['id']), ['a']);
    });

    test('passes backend failures to the caller', () {
      final adapter = FirebaseFirestoreAdapter(_BrokenFirestore());

      expect(
        adapter.getDocument('requests', 'a'),
        throwsA(isA<FirebaseException>()),
      );
      expect(
        adapter.queryDocuments('requests'),
        throwsA(isA<FirebaseException>()),
      );
      expect(
        () => adapter.setDocument('requests', 'a', {}),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  group('SharedPreferencesService', () {
    test('stores and clears the session', () async {
      SharedPreferences.setMockInitialValues({});
      final service = SharedPreferencesService(
        await SharedPreferences.getInstance(),
      );

      await service.setSignedIn(true);
      await service.setCurrentUserId('u1');
      await service.setPreferredLocale('am');
      expect(service.isSignedIn, isTrue);
      expect(service.currentUserId, 'u1');

      await service.clearSession();
      expect(service.isSignedIn, isFalse);
      expect(service.currentUserId, isNull);
      expect(service.preferredLocale, 'am');
    });

    test('passes storage failures to the caller', () {
      final service = SharedPreferencesService(_BrokenPreferences());

      expect(service.setSignedIn(true), throwsException);
    });
  });

  group('SharedPreferencesSessionStore', () {
    Future<SharedPreferencesSessionStore> store(
      Map<String, Object> values,
    ) async {
      SharedPreferences.setMockInitialValues(values);
      return SharedPreferencesSessionStore.create();
    }

    test('restores the saved user and clears it', () async {
      final session = await store({});
      await session.writeUser(_user);
      expect(await session.readUser(), _user);

      await session.clear();
      expect(await session.readUser(), isNull);
    });

    test('treats corrupt data as signed out', () async {
      final session = await store({
        SharedPreferencesSessionStore.userKey: '{not json',
      });

      expect(await session.readUser(), isNull);
    });

    test('passes a failed write to the caller', () {
      final session = SharedPreferencesSessionStore(_BrokenPreferences());

      expect(session.writeUser(_user), throwsException);
    });
  });
}
