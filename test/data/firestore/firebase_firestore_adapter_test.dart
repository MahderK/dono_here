import 'package:dono_here/data/firestore/firebase_firestore_adapter.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseFirestoreAdapter adapter;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    adapter = FirebaseFirestoreAdapter(firestore);
  });

  test('a stored document can be read back by id', () async {
    await adapter.setDocument('things', 'a', {'id': 'a', 'size': 3});

    expect(await adapter.getDocument('things', 'a'), {'id': 'a', 'size': 3});
  });

  test('a missing document returns null', () async {
    expect(await adapter.getDocument('things', 'missing'), isNull);
  });

  test('setDocument replaces the whole document', () async {
    await adapter.setDocument('things', 'a', {'id': 'a', 'size': 3, 'x': 1});
    await adapter.setDocument('things', 'a', {'id': 'a', 'size': 4});

    expect(await adapter.getDocument('things', 'a'), {'id': 'a', 'size': 4});
  });

  test('queryDocuments matches every where entry', () async {
    await adapter.setDocument('things', 'a', {
      'id': 'a',
      'color': 'red',
      'on': true,
    });
    await adapter.setDocument('things', 'b', {
      'id': 'b',
      'color': 'red',
      'on': false,
    });
    await adapter.setDocument('things', 'c', {
      'id': 'c',
      'color': 'blue',
      'on': true,
    });

    final both = await adapter.queryDocuments(
      'things',
      where: {'color': 'red', 'on': true},
    );
    expect(both.map((d) => d['id']), ['a']);

    final all = await adapter.queryDocuments('things');
    expect(all, hasLength(3));
  });
}
