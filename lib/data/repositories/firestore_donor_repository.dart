import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/donor_profile.dart';
import '../../domain/models/enums.dart';
import '../../domain/repositories/donor_repository.dart';
import 'firestore_document_store.dart';

class FirestoreDonorRepository implements DonorRepository {
  FirestoreDonorRepository(this._store);

  final FirestoreDocumentStore _store;
  static const _collection = 'donorProfiles';

  @override
  Future<DonorProfile?> getDonorProfile(String id) async {
    final data = await _store.get(_collection, id);
    return data == null ? null : _fromMap(id, data);
  }

  @override
  Future<DonorProfile?> getByUserId(String userId) async {
    final profiles = await _store.query(
      _collection,
      equals: {'userId': userId},
    );
    if (profiles.isEmpty) return null;
    return _fromMap(profiles.first['id'] as String, profiles.first);
  }

  @override
  Future<List<DonorProfile>> getAvailableDonors() async {
    final profiles = await _store.query(
      _collection,
      equals: {'isAvailable': true, 'isVisible': true},
    );
    return profiles
        .map((data) => _fromMap(data['id'] as String, data))
        .toList();
  }

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfile profile) async {
    final saved = profile.copyWith(
      // Keep coordinates approximate in storage and in all reads.
      latitude: _roundCoordinate(profile.latitude),
      longitude: _roundCoordinate(profile.longitude),
    );
    await _store.set(_collection, saved.id, _toMap(saved));
    return saved;
  }

  static double _roundCoordinate(double value) =>
      (value * 100).roundToDouble() / 100;

  static Map<String, dynamic> _toMap(DonorProfile profile) => {
    'id': profile.id,
    'userId': profile.userId,
    'area': profile.area,
    'bloodType': profile.bloodType.name,
    'lastDonation': profile.lastDonation == null
        ? null
        : Timestamp.fromDate(profile.lastDonation!),
    'latitude': profile.latitude,
    'longitude': profile.longitude,
    'isAvailable': profile.isAvailable,
    'isVisible': profile.isVisible,
    'updatedAt': Timestamp.fromDate(profile.updatedAt),
  };

  static DonorProfile _fromMap(String id, Map<String, dynamic> data) {
    final bloodTypeName = data['bloodType'] as String?;
    final bloodType = BloodType.values.firstWhere(
      (value) => value.name == bloodTypeName,
      orElse: () => BloodType.oPositive,
    );
    final lastDonationRaw = data['lastDonation'];
    final updatedAtRaw = data['updatedAt'];
    return DonorProfile(
      id: id,
      userId: data['userId'] as String? ?? '',
      area: data['area'] as String? ?? '',
      bloodType: bloodType,
      lastDonation: lastDonationRaw is Timestamp
          ? lastDonationRaw.toDate()
          : lastDonationRaw is DateTime
          ? lastDonationRaw
          : null,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      isAvailable: data['isAvailable'] as bool? ?? false,
      isVisible: data['isVisible'] as bool? ?? false,
      updatedAt: updatedAtRaw is Timestamp
          ? updatedAtRaw.toDate()
          : updatedAtRaw is DateTime
          ? updatedAtRaw
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
