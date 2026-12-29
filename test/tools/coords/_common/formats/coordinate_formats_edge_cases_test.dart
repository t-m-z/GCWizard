import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/_common/formats/makaney/logic/makaney.dart';
import 'package:gc_wizard/tools/coords/_common/formats/mgrs_utm/logic/mgrs.dart';
import 'package:gc_wizard/tools/coords/_common/formats/natural_area_code/logic/natural_area_code.dart';
import 'package:gc_wizard/tools/coords/_common/formats/reversewherigo_waldmeister/logic/reverse_wherigo_waldmeister.dart';
import 'package:gc_wizard/tools/coords/_common/formats/xyz/logic/xyz.dart';
import 'package:gc_wizard/tools/coords/_common/logic/ellipsoid.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final ells = Ellipsoid.WGS84;

  void expectNear(LatLng? actual, LatLng expected, double tolerance) {
    expect(actual, isNotNull);
    expect(actual!.latitude, closeTo(expected.latitude, tolerance));
    expect(actual.longitude, closeTo(expected.longitude, tolerance));
  }

  group('XYZ in all quadrants', () {
    for (var coord in const [LatLng(50, 10), LatLng(50, 100), LatLng(-16, -66.4), LatLng(50, -170)]) {
      test('$coord', () => expectNear(XYZCoordinate.fromLatLon(coord, ells).toLatLng(ells: ells), coord, 1e-6));
    }
  });

  group('MGRS at the eastern border of a zone', () {
    for (var zone = 1; zone <= 60; zone++) {
      test('zone $zone', () {
        var coord = LatLng(0.5, zone * 6 - 180 - 0.05);
        expectNear(MGRSCoordinate.fromLatLon(coord, ells).toLatLng(ells: ells), coord, 1e-6);
      });
    }
  });

  group('Makaney', () {
    test('example of the standard', () {
      expect(MakaneyCoordinate.fromLatLon(const LatLng(24.4973, 44.38599999999997)).text, 'THUN+MW9K');
    });
    test('rounds', () {
      expect(MakaneyCoordinate.fromLatLon(const LatLng(46.63206, 0.722733)).text, 'MITU+T4A');
    });
    test('letter without value', () => expect(MakaneyCoordinate.parse('V75V+8Q'), null));
  });

  test('Natural Area Code at the border of the world', () {
    expect(NaturalAreaCodeCoordinate.fromLatLon(const LatLng(90, 180)).toString(), 'X: ZZZZZZZZ\nY: ZZZZZZZZ');
    expect(NaturalAreaCodeCoordinate.fromLatLon(const LatLng(-90, -180)).toString(), 'X: 00000000\nY: 00000000');
  });

  group('Waldmeister with one component 0', () {
    for (var coord in const [LatLng(-10, 0), LatLng(0, -10), LatLng(10, 0), LatLng(0, 10)]) {
      test('$coord',
          () => expectNear(ReverseWherigoWaldmeisterCoordinate.fromLatLon(coord).toLatLng(), coord, 1e-5));
    }
  });
}
