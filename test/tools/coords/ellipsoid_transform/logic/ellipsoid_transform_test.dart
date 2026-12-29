import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/ellipsoid_transform/logic/ellipsoid_transform.dart';
import 'package:latlong2/latlong.dart';

int _index(String name) => transformableDates.firstWhere((date) => date.name.endsWith(name)).transformationIndex!;

LatLng _toWgs84(String name, LatLng coord) => ellipsoidTransformLatLng(coord, _index(name), false, false);

double _distance(LatLng a, LatLng b) => const Distance(roundResult: false).as(LengthUnit.Meter, a, b);

void main() {
  group('EllipsoidTransform.ellipsoidTransformLatLng:', () {
    test('S42/83 1995 and 2001 are close to each other', () {
      const coord = LatLng(52.5, 13.4);
      expect(_distance(_toWgs84('S42/83(Pulkowo) 1995', coord), _toWgs84('S42/83(Pulkowo) 2001', coord)), lessThan(3));
    });

    // Expected values: position vector transformation with the parameters of EPSG:1641, calculated separately
    test('IRL 1965', () {
      expect(_distance(_toWgs84('IRL 1965', const LatLng(53.35, -6.26)), const LatLng(53.35023665, -6.26095914)), lessThan(0.5));
    });

    // Reference: EPSG:1133, three parameters, mean for Europe
    test('ED50', () {
      expect(_distance(_toWgs84('ED50', const LatLng(50, 8)), const LatLng(49.99917859, 7.99881532)), lessThan(8));
    });

    test('longitudes beyond 90 degrees', () {
      for (var lon in [-179.0, -120.0, -91.0, 91.0, 120.0, 179.0]) {
        expect(_toWgs84('S42/83(Pulkowo) 2001', LatLng(50, lon)).longitude, closeTo(lon, 0.01));
      }
    });
  });
}
