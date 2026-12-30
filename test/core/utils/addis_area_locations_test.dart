import 'package:dono_here/core/utils/addis_area_locations.dart';
import 'package:dono_here/core/utils/addis_areas.dart';
import 'package:dono_here/core/utils/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every area in the dropdown has a centre, and nothing extra', () {
    expect(kAddisAreaCenters.keys.toSet(), kAddisAreas.toSet());
  });

  test('the centre of each area maps back to that area', () {
    for (final entry in kAddisAreaCenters.entries) {
      expect(
        nearestAddisArea(entry.value.latitude, entry.value.longitude),
        entry.key,
        reason: entry.key,
      );
    }
  });

  test('a point a few hundred metres from Bole is still Bole', () {
    expect(nearestAddisArea(8.9985, 38.7880), 'Bole');
  });

  test('a position far from Addis Ababa has no area', () {
    expect(nearestAddisArea(-1.2921, 36.8219), isNull); // Nairobi
    expect(nearestAddisArea(8.5400, 39.2700), isNull); // Adama
  });

  test('addisAreaCenter returns null for an unknown area', () {
    expect(addisAreaCenter('Bole'), isNotNull);
    expect(addisAreaCenter('Nowhere'), isNull);
  });

  test('coarsenCoordinate rounds to 2 decimals (about 1 km)', () {
    expect(coarsenCoordinate(8.99612), 9.0);
    expect(coarsenCoordinate(38.78604), 38.79);
    expect(coarsenCoordinate(-1.2349), -1.23);
  });

  test(
    'haversineKm is zero for the same point and about 111 km per degree',
    () {
      expect(
        haversineKm(
          fromLatitude: 9,
          fromLongitude: 38,
          toLatitude: 9,
          toLongitude: 38,
        ),
        0,
      );
      expect(
        haversineKm(
          fromLatitude: 9,
          fromLongitude: 38,
          toLatitude: 10,
          toLongitude: 38,
        ),
        closeTo(111.2, 0.5),
      );
    },
  );
}
