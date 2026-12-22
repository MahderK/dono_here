import '../../domain/models/donor_profile.dart';
import '../../domain/repositories/donor_repository.dart';
import 'donor_profile_firestore_mapper.dart';
import 'firestore_adapter.dart';
import 'firestore_collections.dart';

/// Rounds a coordinate to 2 decimal places (about 1 km). Requesters get this
/// approximate location, never the donor's exact point.
double approximateCoordinate(double value) => (value * 100).round() / 100;

/// Donor profiles stored in Cloud Firestore, behind [DonorRepository].
class FirestoreDonorRepository implements DonorRepository {
  FirestoreDonorRepository(this._adapter);

  final FirestoreAdapter _adapter;

  static const String _collection = FirestoreCollections.donorProfiles;

  @override
  Future<DonorProfile?> getDonorProfile(String id) async {
    final data = await _adapter.getDocument(_collection, id);
    return data == null ? null : donorProfileFromFirestore(data);
  }

  /// The donor's own profile, with the exact saved location.
  @override
  Future<DonorProfile?> getByUserId(String userId) async {
    final documents = await _adapter.queryDocuments(
      _collection,
      where: {'userId': userId},
    );
    if (documents.isEmpty) return null;
    return donorProfileFromFirestore(documents.first);
  }

  /// The list requesters see: only donors who are available AND visible (same
  /// rule as Milestone 1), with an approximate location.
  @override
  Future<List<DonorProfile>> getAvailableDonors() async {
    final documents = await _adapter.queryDocuments(
      _collection,
      where: {'isAvailable': true, 'isVisible': true},
    );
    return documents
        .map(donorProfileFromFirestore)
        .map(
          (profile) => profile.copyWith(
            latitude: approximateCoordinate(profile.latitude),
            longitude: approximateCoordinate(profile.longitude),
          ),
        )
        .toList();
  }

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfile profile) async {
    await _adapter.setDocument(
      _collection,
      profile.id,
      donorProfileToFirestore(profile),
    );
    return profile;
  }
}
