// Wetter und Alkohol: die Fälle der alten App, dazu berichtigte und neue.
import 'package:gcw_core/domain/alcohol/alcohol.dart';
import 'package:gcw_core/domain/weather/weather.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<ToolOutput>> run(String id, Map<String, Object?> values) async =>
      [
        for (final section
            in ((await runOk(id, values)) as SectionsOutput).sections)
          section.output,
      ];
  Future<List<String>> hints(String id, Map<String, Object?> values) async => [
    for (final row in ((await run(id, values)).last as TableOutput).rows)
      row.single,
  ];

  test('Formeln wie in der alten App', () {
    String fixed(double Function(Air) index, double t, double h) =>
        index((celsius: t, humidity: h)).toStringAsFixed(3);
    expect(fixed(heatIndex, 56, 30), '87.287');
    expect(fixed(heatIndex, 0, 0), '-8.785');
    expect(fixed(humidex, 0, 0), '-5.556');
    expect(fixed(humidex, 27, 40), '29.351');
    expect(fixed(humidex, 45, 100), '92.503');
    expect(fixed(humidex, 30, 15), '27.972');
    expect(fixed(summerSimmerIndex, 45, 55), '59.976');
    expect(fixed(summerSimmerIndex, 18, 75), '20.522');
    expect(fixed(wetBulbTemperature, 38, 50), startsWith('29.17'));
    expect(fixed(wetBulbTemperature, 50, 10), '24.277');
    expect(windchill(-10, 5), closeTo(-17.44659325560164, 1e-9));
    expect(windchill(-15, 10), closeTo(-26.927620614773048, 1e-9));
    expect(dewPoint((celsius: 20, humidity: 100)), closeTo(20, 1e-9));
    expect(dewPoint((celsius: 20, humidity: 0)), isNull);
  });

  test('Einheiten und Hinweise', () async {
    final heat = await run('heatindex', {
      'temperature': 86,
      'temperature_unit': 'fahrenheit',
      'humidity': 60,
    });
    expect(heat.first.display, '32.832 °C');
    expect(double.parse(heat.first.copy!), closeTo(32.832, 0.001));
    expect(await hints('heatindex', {'temperature': 20, 'humidity': 10}), [
      'heatindex.low_temperature',
      'heatindex.low_humidity',
    ]);
    expect((await run('humidex', {'humidity': 0})), hasLength(2));
    expect((await run('humidex', {}))[1].display, '21.381 °C');
  });

  test('der Hinweis hängt nicht von der Einheit des Ergebnisses ab', () async {
    // Die alte App verglich hier die Zahl in °F mit den Grenzen in °C.
    for (final unit in ['celsius', 'fahrenheit', 'kelvin']) {
      expect(await hints('humidex', {'output_unit': unit}), [
        'humidex.index_yellow',
      ]);
      expect(
        await hints('windchill', {
          'temperature': -20,
          'wind_speed': 30,
          'output_unit': unit,
        }),
        ['windchill.index_blue'],
      );
    }
  });

  test('Feuchtkugeltemperatur: dunkelrot erst über 35 °C', () async {
    expect(
      await hints('wet_bulb_temperature', {'temperature': 35, 'humidity': 95}),
      ['wet_bulb_temperature.index_red'],
    );
    expect(
      await hints('wet_bulb_temperature', {'temperature': 40, 'humidity': 90}),
      ['wet_bulb_temperature.index_dark_red'],
    );
  });

  test('Windchill: Grenzen der Formel', () async {
    expect(await hints('windchill', {'wind_speed': 5}), [
      'windchill.index_white',
    ]);
    expect(await hints('windchill', {'wind_speed': 4, 'temperature': 11}), [
      'windchill.high_temperature',
      'windchill.low_wind',
    ]);
  });

  test('Fehler bei Wetterwerten', () async {
    for (final (id, field, value, code) in [
      ('heatindex', 'humidity', 101, 'error_weather_humidity'),
      ('humidex', 'temperature', -101, 'error_weather_temperature'),
      ('windchill', 'wind_speed', -1, 'error_weather_wind'),
      ('beaufort', 'value', -1, 'error_beaufort_speed'),
    ]) {
      final error = await runErr(id, {field: value});
      expect(error.code, code);
      expect(error.fields['field'], field);
    }
  });

  test('Beaufort', () async {
    // Grenzen der Skala in m/s, https://de.wikipedia.org/wiki/Beaufortskala
    const limits = [
      (0.0, 0.2),
      (0.3, 1.5),
      (1.6, 3.3),
      (3.4, 5.4),
      (5.5, 7.9),
      (8.0, 10.7),
      (10.8, 13.8),
      (13.9, 17.1),
      (17.2, 20.7),
      (20.8, 24.4),
      (24.5, 28.4),
      (28.5, 32.6),
    ];
    for (final (force, limit) in limits.indexed) {
      expect(beaufortSpeeds(force), limit, reason: '$force');
      expect(beaufort(limit.$1), force);
      expect(beaufort(limit.$2), force);
    }
    expect(beaufort(500), 17);
    expect((await runOk('beaufort', {})).copy, '9');
    Future<String?> speeds(num force, String unit) async => (await runOk(
      'beaufort',
      {'direction': 'from', 'value': force, 'unit': unit},
    )).copy;
    expect(await speeds(9, 'knot'), '40 – 47 kn');
    expect(await speeds(9, 'meters_per_second'), '20.8 – 24.4 m/s');
    expect(await speeds(17, 'kilometers_per_hour'), '≥ 202 km/h');
    expect(await speeds(9, 'kilometers_per_second'), '0.0208 – 0.0244 km/s');
    for (final force in [2.5, 18, -1]) {
      expect(
        (await runErr('beaufort', {'direction': 'from', 'value': force})).code,
        'error_beaufort_force',
      );
    }
  });

  test('Alkoholmenge in alle Richtungen', () async {
    Future<ToolOutput> of(String calculate, [Map<String, Object?>? more]) =>
        runOk('alcoholmass', {'calculate': calculate, ...?more});
    expect((await of('mass')).display, '19.731 g');
    expect(
      (await of('volume', {'volume_unit': 'liter', 'mass': 19.731})).display,
      '0.5 l',
    );
    expect((await of('abv', {'mass': 19.731})).display, '5 %');
    expect(
      (await runErr('alcoholmass', {'calculate': 'abv', 'mass': 500})).code,
      'error_alcoholmass_full',
    );
    expect(
      (await runErr('alcoholmass', {'volume': 0})).code,
      'error_alcohol_positive',
    );
    expect(
      (await runErr('alcoholmass', {'abv': 101})).code,
      'error_alcohol_abv',
    );
    // Das gesuchte Feld wird nicht geprüft.
    expect((await of('mass', {'mass': 0})).display, '19.731 g');
  });

  test('Blutalkohol je Verfahren', () async {
    // Von Hand gerechnet, 80 kg, 180 cm, 40 Jahre, 80 g Alkohol.
    const body = (drinker: Drinker.men, weight: 80.0, height: 180.0, age: 40);
    final men = bloodAlcohol(80, body);
    expect(men['Widmark']!.$1, closeTo(1 / 0.7, 1e-12));
    expect(men['Widmark']!.$2, closeTo(1 / 0.68, 1e-12));
    expect(men['Widmark/Seidl']!.$1, closeTo(1 / 0.76416, 1e-9));
    expect(men['Widmark/Ulrich']!.$1, closeTo(1 / 0.7414, 1e-9));
    // 44,8686 l Wasser.
    expect(
      men['Widmark/Watson']!.$1,
      closeTo(80 * 0.8 / (1.055 * 44.8686), 1e-9),
    );
    // Watson und Eicker stimmen für Frauen von knapp 33 Jahren überein.
    final women = bloodAlcohol(50, (
      drinker: Drinker.women,
      weight: 60,
      height: 165,
      age: 33,
    ));
    expect(
      women['Widmark/Watson/Eicker']!.$1,
      closeTo(women['Widmark/Watson']!.$1, 0.001),
    );
    final table = (await runOk('bloodalcoholcontent', {
      'person': 'children',
    })) as TableOutput;
    expect(table.rows, hasLength(1));
    final missing =
        (await runOk('bloodalcoholcontent', {'age': 0})) as TableOutput;
    expect(missing.rows.last, ['Widmark/Watson', '-']);
    expect(
      (await runErr('bloodalcoholcontent', {'weight': 0})).fields['field'],
      'weight',
    );
  });
}
