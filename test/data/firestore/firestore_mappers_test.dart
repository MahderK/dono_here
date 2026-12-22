import 'package:dono_here/data/firestore/donor_profile_firestore_mapper.dart';
import 'package:dono_here/data/firestore/user_firestore_mapper.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('donor profile mapper', () {
    DonorProfile profile({DateTime? lastDonation}) => DonorProfile(
      id: 'donor-1',
      userId: 'user-2',
      area: 'Bole',
      bloodType: BloodType.oPositive,
      lastDonation: lastDonation,
      latitude: 9.03,
      longitude: 38.74,
      isAvailable: true,
      isVisible: false,
      updatedAt: DateTime.utc(2026, 12, 1, 8, 30),
    );

    test('round trip keeps every field (UTC dates)', () {
      final original = profile(lastDonation: DateTime.utc(2026, 11, 20));
      final copy = donorProfileFromFirestore(donorProfileToFirestore(original));
      expect(copy, original);
    });

    test('a date picked in local time reads back as the same day', () {
      final original = profile(lastDonation: DateTime(2026, 12, 10));
      final copy = donorProfileFromFirestore(donorProfileToFirestore(original));
      expect(copy.lastDonation, DateTime(2026, 12, 10));
      expect(copy.lastDonation!.day, 10);
    });

    test('no last donation is stored as null and reads back as null', () {
      final map = donorProfileToFirestore(profile());
      expect(map['lastDonation'], isNull);
      expect(donorProfileFromFirestore(map).lastDonation, isNull);
    });

    test('an unknown blood type is rejected with a FormatException', () {
      final map = donorProfileToFirestore(profile())..['bloodType'] = 'zzz';
      expect(
        () => donorProfileFromFirestore(map),
        throwsA(isA<FormatException>()),
      );
    });

    test('a missing field is rejected with a FormatException', () {
      final map = donorProfileToFirestore(profile())..remove('area');
      expect(
        () => donorProfileFromFirestore(map),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('user mapper', () {
    test('round trip keeps every field', () {
      final original = User(
        id: 'user-9',
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '0911000000',
        role: UserRole.donor,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      expect(userFromFirestore(userToFirestore(original)), original);
    });

    test('an unknown role is rejected with a FormatException', () {
      final map = userToFirestore(
        User(
          id: 'u',
          fullName: 'n',
          email: 'e',
          phoneNumber: 'p',
          role: UserRole.donor,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      )..['role'] = 'king';
      expect(() => userFromFirestore(map), throwsA(isA<FormatException>()));
    });
  });
}
