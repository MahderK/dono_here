import 'package:dono_here/core/providers/firestore_request_overrides.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_firestore_adapter.dart';

void main() {
  test('requests are read from Firestore, not seed data', () async {
    final container = ProviderContainer(
      overrides: firestoreRequestOverrides(FakeFirestoreAdapter()),
    );
    addTearDown(container.dispose);

    final requests = await container
        .read(bloodRequestRepositoryProvider)
        .getOpenRequests();

    expect(requests, isEmpty);
  });
}