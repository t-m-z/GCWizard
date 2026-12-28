// Einheiten (EXT-038): Aufbau der Daten und Stichproben je Kategorie.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  UnitCategory category(String key) =>
      unitCategories.firstWhere((c) => c.key == key);

  group('Aufbau', () {
    test('Kategorien haben eindeutige Schlüssel', () {
      final keys = [for (final c in unitCategories) c.key];
      expect(keys.toSet(), hasLength(keys.length));
    });

    for (final c in unitCategories) {
      test('${c.key}: Schlüssel eindeutig, Faktoren brauchbar', () {
        final keys = [for (final u in c.units) u.key];
        expect(keys.toSet(), hasLength(keys.length));
        // Zwei Einheiten mit demselben Text wären in der Auswahl nicht zu
        // unterscheiden.
        final labels = [for (final u in c.units) u.labelKey];
        expect(labels.toSet(), hasLength(labels.length));
        for (final u in c.units) {
          expect(u.factor.isFinite && u.factor != 0, isTrue, reason: u.key);
          expect(u.offset.isFinite, isTrue, reason: u.key);
        }
        expect(
          c.units.where((u) => u.factor == 1 && u.offset == 0),
          isNotEmpty,
          reason: 'Basiseinheit fehlt',
        );
      });
    }
  });

  group('Stichproben', () {
    const cases = [
      ('acceleration', 1.0, 'standard_gravity', 'gal', 980.665),
      ('angle', 180.0, 'degree', 'radian', 3.141592653589793),
      ('area', 1.0, 'square_mile', 'acre', 640.0),
      ('density', 1.0, 'gram_per_milliliter', 'kilogram_per_cubic_meter', 1e3),
      ('energy', 1.0, 'calorie', 'joule', 4.1868),
      ('energy', 1.0, 'kilowatt_hour', 'megajoule', 3.6),
      ('force', 1.0, 'pound_force', 'newton', 4.4482216152605),
      ('length', 1.0, 'mile', 'foot', 5280.0),
      ('length', 1.0, 'inch', 'millimeter', 25.4),
      ('mass', 1.0, 'gram', 'milligram', 1000.0),
      ('mass', 1.0, 'pound', 'ounce', 16.0),
      ('power', 1.0, 'metric_horsepower', 'watt', 735.49875),
      ('power', 1.0, 'kilowatt', 'watt', 1000.0),
      ('pressure', 1.0, 'atmosphere', 'hectopascal', 1013.25),
      ('temperature', 0.0, 'kelvin', 'fahrenheit', -459.67),
      ('temperature', 100.0, 'celsius', 'delisle', 0.0),
      ('temperature', 100.0, 'celsius', 'romer', 60.0),
      ('temperature', 491.67, 'rankine', 'celsius', 0.0),
      ('time', 1.0, 'week', 'hour', 168.0),
      ('typography', 1.0, 'inch', 'dtp_pica', 6.0),
      ('velocity', 1.0, 'knot', 'kilometers_per_hour', 1.852),
      ('velocity', 1.0, 'mach_20', 'meters_per_second', 343.46),
      ('velocity', 1.0, 'mach_0', 'meters_per_second', 331.5),
      ('velocity', 1.0, 'mach_minus_50', 'meters_per_second', 299.63),
      ('volume', 1.0, 'us_liquid_gallon', 'cubic_inch', 231.0),
    ];
    for (final (key, value, from, to, expected) in cases) {
      test('$value $from = $expected $to', () {
        final c = category(key);
        final result = convertUnit(value, c.unitByKey(from), c.unitByKey(to));
        expect(result, closeTo(expected, 1e-9));
        // Der Rückweg landet wieder beim Ausgangswert.
        final back = convertUnit(result, c.unitByKey(to), c.unitByKey(from));
        expect(back, closeTo(value, 1e-9));
      });
    }
  });
}
