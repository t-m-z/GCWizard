import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/coords/_common/logic/ellipsoid.dart';
import 'package:gc_wizard/tools/coords/intersect_bearing_and_circle/logic/intersect_geodetic_and_circle.dart';
import 'package:gc_wizard/utils/coordinate_utils.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group("Intersection.intersection:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'coord1': const LatLng(48.736666666667, 8.004666667), 'bearing': 11.25, 'center': const LatLng(48.7533333333333, 8.020833333333), 'radius': 2000.0,
        'expectedOutput': [
          const LatLng(48.738596, 8.005247),
          const LatLng(48.770895, 8.014967)
        ]},
      // returned the same point twice
      {'coord1': const LatLng(81.388956, -56.027471), 'bearing': 238.91185522415833, 'center': const LatLng(81.359503, -55.983477), 'radius': 3915.3844399358127,
        'expectedOutput': [
          const LatLng(81.394471, -55.966292),
          const LatLng(81.373540, -56.197486)
        ]},
      // returned no point
      {'coord1': const LatLng(50.191963, -48.129967), 'bearing': 45.35314425508499, 'center': const LatLng(50.192147, -48.129668), 'radius': 29.481758492692695,
        'expectedOutput': [
          const LatLng(50.191964, -48.129966),
          const LatLng(50.192336, -48.129379)
        ]},
    ];

    for (var elem in _inputsToExpected) {
      test('coord1: ${elem['coord1']}, bearing: ${elem['bearing']}, center: ${elem['center']}, radius: ${elem['radius']}', () {
        var actual = intersectGeodeticAndCircle(elem['coord1'] as LatLng, elem['bearing'] as double, elem['center'] as LatLng, elem['radius'] as double, Ellipsoid.WGS84);
        var expected = elem['expectedOutput'] as List<LatLng>;
        expect(actual.length, expected.length);
        for (int i = 0; i < actual.length; i++) {
          expect(equalsLatLng(actual[i], expected[i], tolerance: 1e-5), true);
        }
      });
    }
  });
}