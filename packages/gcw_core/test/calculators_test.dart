// Rechner für Mathematik und Physik: die Fälle der alten App, dazu berichtigte
// und neue.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<String?>> sections(
    String id,
    Map<String, Object?> values,
  ) async => [
    for (final section
        in ((await runOk(id, values)) as SectionsOutput).sections)
      switch (section.output) {
        TableOutput(:final rows) => rows.single.single,
        final output => output.copy,
      },
  ];

  test('komplexe Zahlen in Polarkoordinaten', () async {
    for (final (a, b, radius, angle) in [
      (0.0, 0.0, '0', '0'),
      (1.91372648, 0.0, '1.91372648', '0'),
      (0.0, 2.4914364, '2.4914364', '90'),
      (0.0, -2.0, '2', '270'),
      (-1.0, 0.0, '1', '180'),
      (1.91372648, 2.4914364, '3.14159265', '52.47135'),
      (3.05909465, 0.71522325, '3.14159265', '13.15950005'),
    ]) {
      expect(await sections('complex_numbers', {'real': a, 'imaginary': b}), [
        radius,
        angle,
      ]);
    }
  });

  test('komplexe Zahlen kartesisch', () async {
    for (final (r, angle, a, b) in [
      (0.0, 52.47135, '0', '0'),
      (3.14159265, 52.47135, '1.91372648', '2.4914364'),
      (2.0, 270.0, '0', '-2'),
    ]) {
      expect(
        await sections('complex_numbers', {
          'direction': 'cartesian',
          'radius': r,
          'angle': angle,
        }),
        [a, b],
      );
    }
  });

  test('quadratische Gleichung', () async {
    Future<List<String?>> solve(num a, num b, num c) =>
        sections('quadratic_equation', {'a': a, 'b': b, 'c': c});
    expect(await solve(1, 2, 1), ['-1', '-1']);
    expect(await solve(1, 2, 0), ['0', '-2']);
    expect(await solve(1, 2, 0.5), ['-0.29289322', '-1.70710678']);
    expect(await solve(1, -1, -1), ['1.61803399', '-0.61803399']);
    expect(await solve(4, -12, -40), ['5', '-2']);
    expect(await solve(1, -4, 4), ['2', '2']);
    expect(await solve(-1, 0, 4), ['-2', '2']);
    expect(await solve(1, 1, 1), [
      '-0.5 + i * 0.8660254',
      '-0.5 - i * 0.8660254',
      'quadratic_equation.complex',
    ]);
    // Eine einzige Lösung, trotz gerundeter Eingaben.
    expect(await solve(0.1, 0.6, 0.9), ['-3', '-3']);
    // Großes b kostet keine Stellen.
    expect(await solve(1, 1e8, 1), ['-0.00000001', '-100000000']);
    expect(await solve(0, 2, 3), ['-1.5', 'quadratic_equation.linear']);
    expect(
      ((await runOk('quadratic_equation', {
        'a': 0,
        'b': 0,
        'c': 0,
      })) as TableOutput).rows,
      [
        ['quadratic_equation.every_number'],
      ],
    );
    expect(
      (await runErr('quadratic_equation', {'a': 0, 'b': 0, 'c': 5})).code,
      'error_quadratic_equation_no_solution',
    );
  });

  test('Zinsen hin und zurück', () async {
    Future<ToolOutput> run(Map<String, Object?> values) =>
        runOk('compoundinterest', values);
    expect((await run({})).display, '1628.895');
    expect((await run({'frequency': 'none'})).display, '1500');
    expect((await run({'frequency': 'monthly'})).display, '1647.009');
    for (final frequency in ['yearly', 'monthly', 'daily365', 'none']) {
      final end = double.parse((await run({'frequency': frequency})).copy!);
      for (final (wanted, value) in [
        ('initial', 1000),
        ('rate', 5),
        ('years', 10),
      ]) {
        final output = await run({
          'calculate': wanted,
          'final': end,
          'frequency': frequency,
        });
        expect(double.parse(output.copy!), closeTo(value, 1e-6));
      }
    }
    expect((await run({'calculate': 'rate'})).display, '7.17734625 %');
    for (final values in [
      {'calculate': 'years', 'rate': 0},
      {'calculate': 'rate', 'years': 0},
      {'calculate': 'years', 'initial': 0},
    ]) {
      expect(
        (await runErr('compoundinterest', values)).code,
        'error_measures_undefined',
      );
    }
  });

  test('Geschwindigkeit und Beschleunigung', () async {
    const id = 'velocity_acceleration';
    const units = {
      'velocity': 20,
      'velocity_unit': 'meters_per_second',
      'acceleration': 2,
    };
    for (final (wanted, text) in [
      ('distance_velocity', '200 m'),
      ('distance_acceleration', '100 m'),
      ('velocity_distance', '10 m/s'),
      ('velocity_acceleration', '20 m/s'),
      ('time_velocity', '5 s'),
      ('time_acceleration', '10 s'),
      ('acceleration_velocity', '2 m/s²'),
      ('acceleration_distance', '2 m/s²'),
    ]) {
      expect(
        (await runOk(id, {'calculate': wanted, ...units})).display,
        text,
        reason: wanted,
      );
    }
    expect((await runOk(id, {})).display, '36 km/h');
    expect((await runErr(id, {'time': 0})).code, 'error_measures_undefined');
    final error = await runErr(id, {'distance': -1});
    expect(error.code, 'error_measures_negative');
    expect(error.fields['field'], 'distance');
    // Das gesuchte Feld zählt nicht.
    expect((await runOk(id, {'velocity': -1})).display, '36 km/h');
  });

  test('Projektile', () async {
    const base = {
      'mass': 1,
      'mass_unit': 'kilogram',
      'velocity': 1,
      'energy': 0.5,
    };
    Future<ToolOutput> run(Map<String, Object?> values) =>
        runOk('projectiles', {...base, ...values});
    expect((await run({})).display, '0.5 J');
    expect((await run({'energy_unit': 'kilojoule'})).copy, '0.0005');
    expect((await run({'calculate': 'mass'})).display, '1 kg');
    expect(
      (await run({'calculate': 'mass', 'mass_unit': 'gram'})).display,
      '1000 g',
    );
    expect((await run({'calculate': 'velocity'})).display, '1 m/s');
    expect((await runOk('projectiles', {})).display, '490 J');
    expect(
      (await runErr('projectiles', {'calculate': 'mass', 'velocity': 0})).code,
      'error_measures_undefined',
    );
    expect(
      (await runErr('projectiles', {'mass': -1})).code,
      'error_measures_negative',
    );
  });

  test('Rektaszension in Grad', () async {
    Future<List<String>> degrees(String value) async => [
      for (final row in ((await runOk('right_ascension_to_degree', {
        'value': value,
      })) as TableOutput).rows)
        row[1],
    ];
    expect(await degrees('4:27:40.386'), [
      '66.918275°',
      "66° 55.0965'",
      '66° 55\' 5.79"',
    ]);
    for (final text in ['4h 27min 40,386s', '4 27 40.386', '4h27′40.386″']) {
      expect((await degrees(text)).first, '66.918275°', reason: text);
    }
    expect((await degrees('0:38:28.39')).first, '9.6182916667°');
    expect((await degrees('-44:27:40.386')).first, '-666.918275°');
    expect((await degrees('0:61:28.39')).first, '15.3682916667°');
    expect(await degrees('-3:8:0'), ['-47°', "-47° 0'", '-47° 0\' 0"']);
    expect(await degrees('0:0:0'), ['0°', "0° 0'", '0° 0\' 0"']);
    expect((await degrees('4.5')).first, '67.5°');
    for (final text in ['', 'abc', '27m 40s', '4.5:3', '4:27:40:3']) {
      expect(
        (await runErr('right_ascension_to_degree', {'value': text})).code,
        'error_right_ascension_format',
        reason: text,
      );
    }
  });

  test('Grad in Rektaszension', () async {
    for (final (value, expected) in [
      ('66.918277', '04:27:40.386'),
      ('-66.918277', '-04:27:40.386'),
      ('66° 55\' 5.79"', '04:27:40.386'),
      ("66° 55.0965'", '04:27:40.386'),
      ('9.618291666666666', '00:38:28.390'),
      ('59.999999999', '04:00:00.000'),
      ('460', '30:40:00.000'),
      ('-0', '00:00:00.000'),
      ('720', '48:00:00.000'),
      ('-47°', '-03:08:00.000'),
    ]) {
      final output = await runOk('right_ascension_to_degree', {
        'direction': 'right_ascension',
        'value': value,
      });
      expect(output.copy, expected, reason: value);
    }
  });

  test('Papierformate', () async {
    Future<List<List<String>>> table(String series, String unit) async =>
        ((await runOk('paperformat', {
          'series': series,
          'unit': unit,
        })) as TableOutput).rows;
    expect((await table('a', 'millimeter'))[4], ['A4', '210 × 297', '623.7']);
    expect((await table('b', 'meter')).first, ['B0', '1 × 1.414', '1.414']);
    expect((await table('us', 'millimeter')).first.last, '1206.45');
    expect((await table('b', 'meter'))[2].last, '0.354');
    // Tabloid hochkant, Ledger quer; die alte App hatte beide vertauscht.
    expect((await table('us', 'inch')).take(2), [
      ['Tabloid', '11 × 17', '187'],
      ['Ledger', '17 × 11', '187'],
    ]);
    for (final (series, rows) in [
      ('a', 11),
      ('b', 11),
      ('c', 11),
      ('d', 11),
      ('us', 7),
      ('ansi', 5),
      ('arch', 6),
    ]) {
      expect(await table(series, 'millimeter'), hasLength(rows));
    }
  });
}
