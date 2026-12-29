import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

/// Rasterkarten und Codes: Beispiele der alten App, Vergleichswerte von PROJ und
/// die Stellen, an denen die alte App falsch rechnete oder abstürzte.
void main() {
  CoordinateFormatInfo format(String key) => coordinateFormatByKey(key)!;

  String write(String key, double lat, double lon, [String? subtype]) {
    final f = format(key);
    return f
        .format(Coordinate(lat, lon), f.options(subtype))
        .replaceAll('\n', ' ');
  }

  Coordinate? read(String key, String text, [String? subtype]) {
    final f = format(key);
    return f.parse(text, f.options(subtype), whole: true);
  }

  void expectPlace(
    Coordinate? actual,
    double lat,
    double lon, [
    double tolerance = 1e-8,
  ]) {
    expect(actual, isNotNull);
    expect(actual!.latitude, closeTo(lat, tolerance));
    expect(actual.longitude, closeTo(lon, tolerance));
  }

  group('Karten gegen PROJ 9 (EPSG)', () {
    for (final (key, subtype, lat, lon, x, y) in [
      ('coords_lambert', '93', 48.85, 2.35, 652301.565, 6861302.726),
      ('coords_lambert', '93_cc42', 48.85, 2.35, 1651945.037, 1963292.769),
      ('coords_lambert', '93_cc50', 48.85, 2.35, 1652290.810, 9072309.035),
      ('coords_lambert', '2008', 50.68, 5.8, 751149.035, 653144.545),
      ('coords_lambert', 'etrs89lcc', 48.85, 2.35, 3458504.694, 2489652.492),
      ('coords_lambert', '72', 50.68, 5.8, 251148.160, 153131.945),
      ('coords_lambert', 'ntf', 48.85, 2.35, 600990.892, 2427961.512),
      ('coords_swissgrid', null, 46.95, 7.44, 600104.109, 199879.628),
      ('coords_swissgridplus', null, 46.95, 7.44, 2600104.109, 1199879.628),
    ]) {
      test('$key ${subtype ?? ''}', () {
        final sub = subtype == null ? null : 'coords_lambert_$subtype';
        final numbers = RegExp(r'-?\d+\.\d+')
            .allMatches(write(key, lat, lon, sub))
            .map((match) => double.parse(match[0]!))
            .toList();
        expect(numbers[0], closeTo(x, 0.0011));
        expect(numbers[1], closeTo(y, 0.0011));
      });
    }

    test('Rijksdriehoek nähert auf 25 cm genau', () {
      final numbers = RegExp(r'-?\d+\.\d+')
          .allMatches(write('coords_dutchgrid', 52.156, 5.387))
          .map((match) => double.parse(match[0]!))
          .toList();
      expect(numbers[0], closeTo(154986.073, 0.25));
      expect(numbers[1], closeTo(463092.091, 0.25));
    });
  });

  group('Codes der alten Tests', () {
    for (final (key, lat, lon, text) in [
      (
        'coords_naturalareacode',
        51.907002,
        9.113159,
        'X: HQRGL6Z7 Y: RMJ1H830',
      ),
      ('coords_naturalareacode', 0.0, 0.0, 'X: H0000000 Y: H0000000'),
      ('coords_maidenhead', 50.6569, 11.35443333, 'JO50QP27MP77QK35'),
      ('coords_gars', 0.0, 0.0, '361HN37'),
      ('coords_gars', 29.06757, 63.98863, '488KY49'),
      ('coords_gars', 90.0, 180.0, '720QZ23'),
      ('coords_gars', -90.0, -180.0, '001AA37'),
      ('coords_dfcigrid', 46.02234102, 3.71204547, 'HG00D7.4'),
      ('coords_makaney', 24.4973, 44.386, 'THUN+MW9K'),
      ('coords_reversewhereigo_day1976', -37.8228, 145.063484, 'jc3q3 u0220'),
      ('coords_reversewhereigo_day1976', 48.857517, 2.351417, 'au8u9 mbbbb'),
      ('coords_reversewhereigo_waldmeister', 0.0, 0.0, '000100 009000 005000'),
      (
        'coords_reversewhereigo_waldmeister',
        -87.08835,
        -179.80245,
        '580497 850012 847837',
      ),
      (
        'coords_reversewherigo_10y_waldmeister',
        0.0,
        0.0,
        '123556 784012 344678',
      ),
      (
        'coords_reversewherigo_10y_waldmeister',
        52.78956,
        14.03168,
        '720598 545963 823979',
      ),
    ]) {
      test('$key $lat $lon', () => expect(write(key, lat, lon), text));
    }

    for (final (key, text, lat, lon) in [
      ('coords_dfcigrid', 'HG00E7.3', 46.02186228161046, 3.750783779014269),
      ('coords_dfcigrid', 'BN08K5.3', 51.01752887368988, -4.53000792821288),
      ('coords_dfcigrid', 'GL02C3.1', 48.845837464134796, 2.3977834702545584),
      ('coords_geohash', '84nys2q8rm9j3', 12.394024736713618, -170.31180599006),
      ('coords_geohash', ' U84nys2q8rm9j3 ', 46.211024251, 25.5985061856),
      ('coords_geohex', 'QD31365480657013431886', 46.211024251, 25.5985061856),
      (
        'coords_quadtree',
        '1203203022132122220122000301310333201333',
        46.2110174566,
        25.598495717,
      ),
      ('coords_openlocationcode', '8GR76H6X+C95QFH', 46.2110175, 25.5984958496),
      ('coords_openlocationcode', '9F28WXR4+', 50.94125, 6.95625),
      ('coords_openlocationcode', '9F28WXR4+FW2X', 50.9411475, 6.95727734375),
      (
        'coords_reversewherigo_hebi63',
        '561343 689689 339076',
        52.3220166667,
        14.1029833333,
      ),
      (
        'coords_reversewherigo_hebi63',
        '683565\n801690\n440187',
        52.3220166667,
        14.1029833333,
      ),
      (
        'coords_slippymap',
        'X584.813499Y363.434344',
        46.211017406,
        25.5984957422,
      ),
      (
        'coords_xyz',
        'X3987428.547121Y1910326.935629Z4581509.856737',
        46.2110174566,
        25.598495717,
      ),
      (
        'coords_swissgrid',
        'y1989048.7411670878x278659.94052181806',
        46.2110174566,
        25.598495717,
      ),
    ]) {
      test('$key lesen: $text', () => expectPlace(read(key, text), lat, lon));
    }

    for (final (key, text) in [
      ('coords_geohex', 'ÖD31365480657013431886'),
      ('coords_maidenhead', 'ÖD31365480657013431886'),
      ('coords_geohash', 'ö84nys2q8rm9j3'),
      ('coords_quadtree', '41203203022132122220122000301310333201333'),
      ('coords_openlocationcode', '1GR76H6X+C95QFH'),
      ('coords_openlocationcode', '9F28WXR4FW'),
      ('coords_mgrs', '35T'),
    ]) {
      test('$key lehnt ab: $text', () => expect(read(key, text), isNull));
    }
  });

  group('Wo die alte App falsch lag', () {
    test('XYZ westlich von Greenwich', () {
      expectPlace(
        read('coords_xyz', '2454489.385642 -5622140.399503 -1739899.032259'),
        -15.935811,
        -66.415092,
        1e-6,
      );
    });
    test('XYZ weit weg von der Erdoberfläche', () {
      expect(read('coords_xyz', '104181 924569 248105'), isNull);
    });
    test('MGRS mit großem Ostwert in Zone 3, 6 und 9', () {
      for (final zone in [3, 6, 9]) {
        final lon = zone * 6 - 180 - 0.05;
        final text = write('coords_mgrs', 0.5, lon);
        expectPlace(read('coords_mgrs', text), 0.5, lon, 1e-6);
      }
    });
    test('Makaney rundet wie der Standard', () {
      expect(write('coords_makaney', 46.63206, 0.722733), 'MITU+T4A');
      expect(read('coords_makaney', 'V75V+8Q'), isNull);
    });
    test('Waldmeister auf dem Äquator und dem Nullmeridian', () {
      for (final (lat, lon) in [(-10.0, 0.0), (0.0, -10.0)]) {
        final text = write('coords_reversewhereigo_waldmeister', lat, lon);
        expectPlace(read('coords_reversewhereigo_waldmeister', text), lat, lon);
      }
    });
    test('Pole und Datumsgrenze', () {
      for (final f in coordinateFormats) {
        for (final lat in [-90.0, 90.0]) {
          for (final lon in [-180.0, 180.0]) {
            final options = f.options();
            final text = f.format(Coordinate(lat, lon), options);
            expect(text, isNot(matches(RegExp('NaN|Infinity|null'))));
            if (!_worldCodes.contains(f.key)) continue;
            final back = f.parse(text, options, whole: true);
            expect(back, isNotNull, reason: '${f.key} $text');
            expect(back!.latitude, closeTo(lat, 0.0834), reason: f.key);
            // Am Pol hat eine S2-Zelle keine Länge.
            if (f.key == 'coords_s2cellshilbert') continue;
            expect(back.longitude.abs(), closeTo(180, 0.0834), reason: f.key);
          }
        }
      }
    });
  });

  group('Fehler', () {
    for (final key in [
      'coords_reversewhereigo_waldmeister',
      'coords_reversewherigo_10y_waldmeister',
    ]) {
      test('$key mit falscher Prüfziffer', () {
        expect(read(key, '580497 850012 847838'), isNull);
        expect(format(key).errorKey, 'error_coordinate_checksum');
      });
    }
    test('außerhalb Frankreichs gibt es kein DFCI-Feld', () {
      expect(write('coords_dfcigrid', 52.5, 13.4), '–');
    });
    test('Slippy Map liest den Zoom aus dem Text', () {
      final text = write('coords_slippymap', 52.5, 13.4, 'coords_slippymap_15');
      expect(text, endsWith('Zoom: 15'));
      expectPlace(
        read('coords_slippymap', text, 'coords_slippymap_15'),
        52.5,
        13.4,
        1e-6,
      );
    });
  });

  test('Erkennung beim Einfügen findet das Format', () {
    for (final (text, key) in [
      ('33U UU 89865 19681', 'coords_mgrs'),
      ('9F4MG98G+CQW', 'coords_openlocationcode'),
      ('JO62QM53', 'coords_maidenhead'),
      ('387MX48', 'coords_gars'),
      ('HG00E7.3', 'coords_dfcigrid'),
      ('580497\n850012\n847837', 'coords_reversewhereigo_waldmeister'),
      ('X: HQRGL6Z7 Y: RMJ1H830', 'coords_naturalareacode'),
      ('u33db2kb923q', 'coords_geohash'),
    ]) {
      expect(
        [
          for (final hit in recognizeCoordinates(coordinateFormats, text))
            hit.format.key,
        ],
        contains(key),
        reason: text,
      );
    }
  });

  group('Erkennung zeigt nur, was naheliegt', () {
    List<String> keys(String text) => [
      for (final hit in recognizeCoordinates(coordinateFormats, text))
        hit.format.key.substring(7),
    ];
    test('Wörter sind keine Koordinaten', () {
      for (final text in ['nichts', 'Hallo', 'geocache']) {
        expect(keys(text), isEmpty);
      }
      expect(read('coords_bosch', 'AAAAAAAAA'), isNotNull);
    });
    test('Grad sind keine Meter in der Schweiz', () {
      expect(keys('50.5 8.25'), ['dec', 'mercator', 'slippymap']);
      expect(keys('2600000 1200000'), containsAll(['swissgridplus']));
      expect(keys('2600000 1200000'), isNot(contains('swissgrid')));
    });
    test('außerhalb des Gebiets, wenn sonst nichts passt', () {
      expect(
        keys('Y: 1989048.7411670878 X: 278659.94052181806'),
        contains('mercator'),
      );
    });
  });

  test('Formate ohne Teilfelder liefern den ganzen Text', () {
    const place = Coordinate(52.51611, 13.37694);
    for (final f in coordinateFormats.where((f) => f.parts.isEmpty)) {
      final options = f.options();
      expect(
        f.partValues(place, options).join(' '),
        f.format(place, options).replaceAll('\n', ' '),
      );
    }
  });
}

/// Codes für die ganze Welt, deren Rand zum letzten Feld gehört.
const _worldCodes = {
  'coords_maidenhead',
  'coords_naturalareacode',
  'coords_openlocationcode',
  'coords_gars',
  'coords_geohash',
  'coords_geo3x3',
  'coords_bosch',
  'coords_s2cellshilbert',
  'coords_makaney',
  'coords_reversewhereigo_waldmeister',
  'coords_reversewherigo_10y_waldmeister',
  'coords_reversewherigo_hebi63',
};
