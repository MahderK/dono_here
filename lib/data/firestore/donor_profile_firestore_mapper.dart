import '../../domain/models/donor_profile.dart';
import '../../domain/models/enums.dart';
import 'map_readers.dart';

/// Domain model -> Firestore document.
///
/// Enums are stored by name ("oPositive"). Dates are stored with
/// `toIso8601String()` exactly as they are (no time zone conversion), so a
/// date picked on the phone reads back as the same day.
Map<String, dynamic> donorProfileToFirestore(DonorProfile profile) => {
  'id': profile.id,
  'userId': profile.userId,
  'area': profile.area,
  'bloodType': profile.bloodType.name,
  'lastDonation': profile.lastDonation?.toIso8601String(),
  'latitude': profile.latitude,
  'longitude': profile.longitude,
  'isAvailable': profile.isAvailable,
  'isVisible': profile.isVisible,
  'updatedAt': profile.updatedAt.toIso8601String(),
};

/// Firestore document -> domain model. Throws [FormatException] on bad data.
DonorProfile donorProfileFromFirestore(Map<String, dynamic> map) =>
    DonorProfile(
      id: readString(map, 'id'),
      userId: readString(map, 'userId'),
      area: readString(map, 'area'),
      bloodType: readEnum(map, 'bloodType', BloodType.values),
      lastDonation: readOptionalDate(map, 'lastDonation'),
      latitude: readDouble(map, 'latitude'),
      longitude: readDouble(map, 'longitude'),
      isAvailable: readBool(map, 'isAvailable'),
      isVisible: readBool(map, 'isVisible'),
      updatedAt: readDate(map, 'updatedAt'),
    );
