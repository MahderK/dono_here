import '../../domain/models/blood_request.dart';
import '../../domain/models/blood_type_compatibility.dart';
import '../../domain/models/donor_profile.dart';
import '../../domain/repositories/matching_repository.dart';
import 'in_memory_store.dart';

class InMemoryMatchingRepository implements MatchingRepository {
  InMemoryMatchingRepository(this._store);

  final InMemoryStore _store;

  @override
  Future<List<DonorProfile>> findDonorsFor(BloodRequest request) async => _store
      .donorProfiles
      .values
      .where(
        (donor) =>
            donor.isAvailable &&
            donor.isVisible &&
            isBloodTypeCompatible(
              donor: donor.bloodType,
              recipient: request.bloodTypeNeeded,
            ),
      )
      .toList();
}
