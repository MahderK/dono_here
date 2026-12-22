import 'package:flutter_riverpod/misc.dart';

import '../../data/firestore/firestore_adapter.dart';
import '../../data/firestore/firestore_blood_request_repository.dart';
import '../../data/firestore/firestore_request_response_repository.dart';
import 'repository_providers.dart';

/// Stores blood requests and responses in Firestore instead of memory.
List<Override> firestoreRequestOverrides(FirestoreAdapter adapter) => [
  bloodRequestRepositoryProvider.overrideWithValue(
    FirestoreBloodRequestRepository(adapter),
  ),
  requestResponseRepositoryProvider.overrideWithValue(
    FirestoreRequestResponseRepository(adapter),
  ),
];