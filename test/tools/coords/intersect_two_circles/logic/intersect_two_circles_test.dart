import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/coords/_common/logic/ellipsoid.dart';
import 'package:gc_wizard/tools/coords/distance_and_bearing/logic/distance_and_bearing.dart';
import 'package:gc_wizard/tools/coords/intersect_two_circles/logic/intersect_two_circles.dart';
import 'package:latlong2/latlong.dart';

void main() {
  double distance(LatLng a, LatLng b) => distanceBearing(a, b, Ellipsoid.WGS84).distance;

  group("IntersectTwoCircles.intersectTwoCircles:", () {
    final half = distance(const LatLng(50, 8), const LatLng(50.1, 8.1)) / 2;

    List<Map<String, Object?>> _inputsToExpected = [
      {'coord1': const LatLng(50, 8), 'radius1': 9000.0, 'coord2': const LatLng(50.1, 8.1), 'radius2': 7000.0, 'expectedOutput': 2},
      {'coord1': const LatLng(50, 8), 'radius1': 90.0, 'coord2': const LatLng(50.1, 8.1), 'radius2': 70.0, 'expectedOutput': 0},
      // center at a pole
      {'coord1': const LatLng(90, 0), 'radius1': 9000.0, 'coord2': const LatLng(89.95, 8), 'radius2': 7000.0, 'expectedOutput': 2},
      {'coord1': const LatLng(-89.95, 8), 'radius1': 9000.0, 'coord2': const LatLng(-90, 0), 'radius2': 7000.0, 'expectedOutput': 2},
      // tangent circles
      {'coord1': const LatLng(50, 8), 'radius1': half, 'coord2': const LatLng(50.1, 8.1), 'radius2': half, 'expectedOutput': 1},
      // radius 0
      {'coord1': const LatLng(50, 8), 'radius1': half * 2, 'coord2': const LatLng(50.1, 8.1), 'radius2': 0.0, 'expectedOutput': 1},
    ];

    for (var elem in _inputsToExpected) {
      test('coord1: ${elem['coord1']}, radius1: ${elem['radius1']}, coord2: ${elem['coord2']}, radius2: ${elem['radius2']}', () {
        var coord1 = elem['coord1'] as LatLng;
        var coord2 = elem['coord2'] as LatLng;
        var radius1 = elem['radius1'] as double;
        var radius2 = elem['radius2'] as double;
        var actual = intersectTwoCircles(coord1, radius1, coord2, radius2, Ellipsoid.WGS84);
        expect(actual.length, elem['expectedOutput']);
        for (var point in actual) {
          expect(distance(coord1, point), closeTo(radius1, 0.01));
          expect(distance(coord2, point), closeTo(radius2, 0.01));
        }
      });
    }
  });
}
