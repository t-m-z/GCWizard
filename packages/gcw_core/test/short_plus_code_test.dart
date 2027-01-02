// Kurze Plus Codes. Die Beispiele sind die Testdaten von Google
// (github.com/google/open-location-code, test_data/shortCodeTests.csv).
import 'dart:io';

import 'package:gcw_core/domain/coordinates/formats/geocodes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  for (final line
      in File('test/fixtures/plus_codes/shortCodeTests.csv').readAsLinesSync()
        ..removeWhere((line) => line.isEmpty || line.startsWith('#'))) {
    test('Google: $line', () {
      final [full, latitude, longitude, short, type] = line.split(',');
      final near = Coordinate(double.parse(latitude), double.parse(longitude));
      expect(completePlusCode(short, near), full);
      if (type == 'B') expect(shortenPlusCode(full, near), short);
    });
  }

  test('über die Datumsgrenze hinweg', () {
    const east = Coordinate(-17.005, 179.999), west = Coordinate(-17.005, -180);
    final full = formatOpenLocationCode(
      const Coordinate(-17.005, -179.999),
      const CoordinateOptions(),
    );
    for (final near in [east, west]) {
      final short = shortenPlusCode(full, near)!;
      expect(short.length, lessThan(full.length));
      expect(completePlusCode(short, near), full);
    }
  });

  Map<String, Object?> input(String code, String near) => {
    'code': code,
    'near': near,
    'format': 'coords_dec',
  };

  Future<List<ToolOutput>> sections(String code, String near) async => [
    for (final section in (await runOk(
      'coords_shortpluscode',
      input(code, near),
    ) as SectionsOutput).sections)
      section.output,
  ];

  test('das Beispiel der Toolliste, mit angehängtem Ort', () async {
    final [place, full, short, map] = await sections(
      'cj+2vx Reading',
      '51.37 -1.21',
    );
    expect(
      (place as CoordinateOutput).coordinate.latitude,
      closeTo(51.37, 0.001),
    );
    expect(full.copy, '9C3W9QCJ+2VX');
    expect(short.copy, 'CJ+2VX');
    expect((map as MapOutput).scene.points, hasLength(2));
  });

  test('zu weit weg oder zu grob: der volle Code mit Hinweis', () async {
    final far = (await sections('9C3W9QCJ+2VX', '52 13'))[2] as TextOutput;
    expect(
      (far.value, far.noticeKey),
      ('9C3W9QCJ+2VX', 'coords_shortpluscode.far'),
    );
    final area = (await sections('9C3W0000+', '51 -1'))[2] as TextOutput;
    expect(
      (area.value, area.noticeKey),
      ('9C3W0000+', 'coords_shortpluscode.area'),
    );
  });

  test('was kein Plus Code ist', () async {
    for (final code in ['+', 'J+2VX', 'CJ+2', 'CJ2VX', 'AB+22', '2200+', '']) {
      final error = await runErr('coords_shortpluscode', input(code, '52 13'));
      expect(error.fields['field'], 'code', reason: code);
    }
  });
}
