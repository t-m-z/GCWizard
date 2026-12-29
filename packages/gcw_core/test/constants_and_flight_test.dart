/// Konstanten, Wettersymbole, Ballistik und Geohashing.
library;

import 'dart:math';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/ballistics/logic/flight.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Map<String, String> _table(ToolOutput output) => {
  for (final [key, value] in (output as TableOutput).rows)
    key.split('.').last: value,
};

void main() {
  group('Konstanten', () {
    test('Schlüssel sind eindeutig, Unsicherheit passt zum Wert', () {
      expect({for (final c in constants) c.key}, hasLength(constants.length));
      String power(String text) =>
          text.contains('×') ? text.split('×').last : '';
      int digits(String text) =>
          text.split('×').first.replaceAll(' ', '').split('.').last.length;
      for (final c in constants.where((c) => c.uncertainty.isNotEmpty)) {
        expect(power(c.uncertainty), power(c.value), reason: c.key);
        expect(digits(c.uncertainty), digits(c.value), reason: c.key);
      }
    });

    test('physikalische Werte hängen zusammen', () {
      double value(String key) {
        final text = constants.firstWhere((c) => c.key == key).value;
        final [number, ...power] = text.replaceAll(' ', '').split('×10^');
        return double.parse(number) *
            pow(10.0, power.isEmpty ? 0 : int.parse(power.single));
      }

      final (h, e, c) = (
        value('planck'),
        value('elementary_charge'),
        value('speed_of_light'),
      );
      void near(String key, double expected) =>
          expect(value(key) / expected, closeTo(1, 1e-8), reason: key);
      near('planck_reduced', h / 2 / pi);
      near('conductance_quantum', 2 * e * e / h);
      near('josephson', 2 * e / h);
      near('von_klitzing', h / e / e);
      near('magnetic_flux_quantum', h / 2 / e);
      near('faraday', e * value('avogadro'));
      near('molar_gas', value('boltzmann') * value('avogadro'));
      near('rydberg_frequency', c * value('rydberg'));
      near(
        'proton_electron_mass_ratio',
        value('proton_mass') / value('electron_mass'),
      );
      near('vacuum_permittivity', 1 / value('vacuum_permeability') / c / c);
      near('fine_structure', e * e / 2 / value('vacuum_permittivity') / h / c);
      near(
        'stefan_boltzmann',
        2 * pow(pi, 5) * pow(value('boltzmann'), 4) / 15 / pow(h, 3) / c / c,
      );
    });

    test('Kopie ohne Gruppen, alte IDs', () async {
      final output = await runOk('constants', {'constant': 'pi'});
      final [value, symbol, names] = (output as SectionsOutput).sections;
      expect(value.output.copy, '3.14159265358979323846264338327950288');
      expect(value.output.display, startsWith('3.14159 26535'));
      expect(symbol.output.copy, 'π');
      expect((names.output as TableOutput).rows, hasLength(3));
    });
  });

  test('Wettersymbole: jedes Symbol hat Bild und Bedeutung', () async {
    for (final (show, count) in [
      ('ww', 100),
      for (final s in ['w', 'a', 'n', 'c', 'cl', 'cm', 'ch']) (s, 10),
    ]) {
      final output = await runOk('weathersymbols', {
        'show': show,
      }, assets: libAssets) as TableOutput;
      expect(output.rows, hasLength(count));
      for (final (i, [number, key]) in output.rows.indexed) {
        expect(int.parse(number), i);
        expect(key, 'weathersymbols.${show}_$i');
        expect(output.images[number], isNotEmpty);
      }
    }
  });

  group('Ballistik', () {
    Future<List<Map<String, String>>> run(
      Map<String, Object?> values,
    ) async => [
      for (final s
          in ((await runOk('ballistics', values)) as SectionsOutput).sections)
        _table(s.output),
    ];

    test('Beispiel von rechner.club', () async {
      final [result] = await run({
        'angle': 60.0,
        'velocity': 10.0,
        'height': 2.0,
      });
      expect(result['duration'], '1.972 s');
      expect(result['distance'], '9.862 m');
      expect(result['max_height'], '5.823 m');
      expect(result['max_velocity'], '11.8 m/s');
    });

    test('jede Vorgabe führt zum selben Flug zurück', () {
      for (final height in [0.0, 2.0, 50.0]) {
        for (final angle in [-30.0, 0.0, 20.0, 45.0, 80.0]) {
          if (height == 0 && angle <= 0) continue;
          final f = flight(angle, 17, 9.81, height);
          for (final given in [
            (f.angle, null, f.duration, null),
            (f.angle, null, null, f.distance),
            (null, null, f.duration, f.distance),
            (null, f.velocity, f.duration, null),
            (null, f.velocity, null, f.distance),
          ]) {
            if (angle == 0 && given.$1 != null && given.$3 != null) continue;
            final found = launches(
              angle: given.$1,
              velocity: given.$2,
              duration: given.$3,
              distance: given.$4,
              gravity: 9.81,
              height: height,
            );
            expect(
              found.any(
                (l) => (l.$1 - angle).abs() < 1e-5 && (l.$2 - 17).abs() < 1e-5,
              ),
              isTrue,
              reason: '$height $angle $given: $found',
            );
          }
        }
      }
    });

    test('Entfernung: flach und steil, zu weit gibt es nicht', () async {
      final values = {'given': 'velocity_distance', 'velocity': 20.0};
      final both = await run({...values, 'distance': 30.0});
      expect(both, hasLength(2));
      expect(both.map((r) => r['distance']), ['30 m', '30 m']);
      final error = await runErr('ballistics', {...values, 'distance': 90.0});
      expect(error.code, 'error_ballistics_impossible');
    });

    test('Luftwiderstand: ohne Widerstand gleich, senkrecht wie Formel', () {
      final free = flight(40, 30, 9.81, 5);
      final nearlyFree = flightWithDrag(40, 30, 9.81, 5, 1e-9)!;
      expect(nearlyFree.distance, closeTo(free.distance, 1e-4));
      expect(nearlyFree.maxHeight, closeTo(free.maxHeight, 1e-5));
      final separate = flightWithSeparateDrag(40, 30, 9.81, 5, 1e-9);
      expect(separate.distance, closeTo(free.distance, 1e-3));
      expect(separate.maxHeight, closeTo(free.maxHeight, 1e-5));
      // Senkrecht hoch und runter ist die getrennte Rechnung genau.
      for (final angle in [90.0, -90.0]) {
        final exact = flightWithSeparateDrag(angle, 30, 9.81, 20, 0.02);
        final steps = flightWithDrag(angle, 30, 9.81, 20, 0.02)!;
        expect(steps.duration, closeTo(exact.duration, 1e-6));
        expect(steps.maxHeight, closeTo(exact.maxHeight, 1e-6));
        expect(steps.maxVelocity, closeTo(exact.maxVelocity, 1e-6));
      }
    });

    test('Luftwiderstand nur mit Winkel und Geschwindigkeit', () async {
      final error = await runErr('ballistics', {
        'given': 'velocity_distance',
        'drag': 'newton',
      });
      expect(error.code, 'error_ballistics_drag');
      final [full] = await run({'drag': 'newton'});
      final [simple] = await run({'drag': 'newton_separate'});
      final [none] = await run({});
      double meters(Map<String, String> r) =>
          double.parse(r['distance']!.split(' ').first);
      expect(meters(full), lessThan(meters(simple)));
      expect(meters(simple), lessThan(meters(none)));
    });

    test('alles 0 stürzt nicht ab', () async {
      await runErr('ballistics', {'acceleration': 0.0});
      await runOk('ballistics', {'velocity': 0.0, 'drag': 'newton'});
      await runErr('ballistics', {'drag': 'newton', 'mass': 0.0});
    });
  });

  group('Geohashing', () {
    Future<SectionsOutput> run(String date, double dow, String field) async =>
        await runOk('geohashing', {
          'date': date,
          'dow_jones': dow,
          'field': field,
          'format': 'coords_dec',
        }) as SectionsOutput;

    // Erstes Beispiel aus dem Comic, die anderen aus den Tests der alten App.
    for (final (date, dow, field, day, latitude, longitude) in [
      (
        '2005-05-26',
        10458.68,
        '37.5, -122.5',
        '2005-05-26',
        37.857713,
        -122.544544,
      ),
      (
        '2015-03-27',
        17673.63,
        '34.1, -111.4',
        '2015-03-27',
        34.520364,
        -111.756415,
      ),
      (
        '2008-09-10',
        11233.91,
        '34.1, -111.4',
        '2008-09-10',
        34.380396,
        -111.695153,
      ),
      // Vor dem 27.05.2008 galt die 30W-Regel nicht, danach zählt der Vortag.
      (
        '2005-05-26',
        10458.68,
        '52.5, 13.4',
        '2005-05-26',
        52.857713,
        13.544544,
      ),
      ('2015-03-30', 17673.63, '52.5, 13.4', '2015-03-27', null, null),
    ]) {
      test('$date $field', () async {
        final output = await run(date, dow, field);
        expect(output.sections[1].output.copy, day);
        final c = (output.sections.first.output as CoordinateOutput).coordinate;
        if (latitude == null) return;
        expect(c.latitude, closeTo(latitude, 1e-6));
        expect(c.longitude, closeTo(longitude!, 1e-6));
      });
    }

    test('westlich von Greenwich bleibt westlich', () async {
      final output = await run('2005-05-26', 10458.68, '51.5, -0.1');
      final c = (output.sections.first.output as CoordinateOutput).coordinate;
      expect(c.longitude, closeTo(-0.544544, 1e-6));
    });

    test('ohne Kurs nur der Tag', () async {
      final output = await run('2026-12-28', 0, '52.5, 13.4');
      expect(output.copy, '2026-12-25');
    });
  });
}
