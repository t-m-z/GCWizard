// Zufallsgeneratoren: Startzahl, Verteilung und die drei Tools.
import 'package:gcw_core/domain/randomizer/seeded_random.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/misc/randomizer_letter/alphabets.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

({String labelKey, String text}) _first(ToolOutput output) {
  final section = (output as SectionsOutput).sections.first;
  return (
    labelKey: section.labelKey,
    text: (section.output as TextOutput).value,
  );
}

Future<({String labelKey, String text})> _run(
  String id,
  Map<String, Object?> values,
) async => _first(await runOk(id, values));

void main() {
  group('SeededRandom', () {
    test('Prüfwerte von xoshiro128++', () {
      final random = SeededRandom.withState([1, 2, 3, 4]);
      expect(
        [for (var i = 0; i < 10; i++) random.next32()],
        [
          641,
          1573767,
          3222811527,
          3517856514,
          836907274,
          4247214768,
          3867114732,
          1355841295,
          495546011,
          621204420,
        ],
      );
    });

    test('jede Zahl kommt etwa gleich oft vor', () {
      for (final sides in [4, 6, 8, 10, 12, 20]) {
        final counts = List.filled(sides, 0);
        // Viele Startzahlen, je ein Wurf: So würfelt die App.
        for (var seed = 0; seed < 60000; seed++) {
          counts[SeededRandom(seed).nextInt(sides)]++;
        }
        final expected = 60000 / sides;
        final chi2 = counts.fold(
          0.0,
          (sum, n) => sum + (n - expected) * (n - expected) / expected,
        );
        // Grenze für 19 Freiheitsgrade und 99,99 %.
        expect(chi2, lessThan(50), reason: '$sides $counts');
      }
    });

    test('ohne Wiederholung: jede Zahl höchstens einmal', () {
      for (var seed = 0; seed < 200; seed++) {
        final all = SeededRandom(seed).draw(100, 40, repeat: false);
        expect([...all]..sort(), [for (var i = 0; i < 40; i++) i]);
      }
      final big = SeededRandom(1).draw(1000, 0x100000000, repeat: false);
      expect(big.toSet(), hasLength(1000));
    });

    test('ohne Wiederholung: jeder Platz gleich verteilt', () {
      final counts = List.filled(5, 0);
      for (var seed = 0; seed < 50000; seed++) {
        counts[SeededRandom(seed).draw(5, 5, repeat: false).last]++;
      }
      for (final n in counts) {
        expect(n, closeTo(10000, 400));
      }
    });
  });

  test('ohne Startzahl kein Lauf', () async {
    expect(
      (await runErr('randomizer_dice', const {})).code,
      'error_field_missing',
    );
    for (final seed in [-1, maxSeed + 1]) {
      expect(
        (await runErr('randomizer_dice', {'seed': seed})).code,
        'error_field_range',
      );
    }
  });

  test('gleiche Startzahl, gleiches Ergebnis – auch in alten Links', () async {
    // Diese Werte dürfen sich nie ändern, sonst zeigen geteilte Links etwas
    // anderes.
    expect(
      (await _run('randomizer_dice', {'seed': 42, 'count': 10})).text,
      '1 1 6 5 4 5 5 4 1 5',
    );
    expect(
      (await _run('randomizer_integer', {
        'seed': 42,
        'count': 5,
        'from': -1000000,
        'to': 1000000,
      })).text,
      '-438496 -161893 -913403 122088 717575',
    );
    expect(
      (await _run('randomizer_letter', {'seed': 42, 'count': 10})).text,
      'QEPWJGKVMG',
    );
  });

  test('Würfel: Werte im Bereich', () async {
    for (final sides in [4, 6, 8, 10, 12, 20]) {
      final out = await _run('randomizer_dice', {
        'seed': 7,
        'count': 1000,
        'sides': 'd$sides',
      });
      final values = out.text.split(' ').map(int.parse).toSet();
      expect(values, {for (var i = 1; i <= sides; i++) i});
    }
  });

  group('Ganze Zahlen', () {
    test('vertauschte Grenzen gelten', () async {
      final values = {'seed': 3, 'count': 20, 'from': -5, 'to': 5};
      expect(
        (await _run('randomizer_integer', values)).text,
        (await _run('randomizer_integer', {
          ...values,
          'from': 5,
          'to': -5,
        })).text,
      );
    });
    test('zu wenige Werte: alle, mit Hinweis', () async {
      final out = await _run('randomizer_integer', {
        'seed': 3,
        'count': 20,
        'repeat': false,
      });
      expect(out.labelKey, 'randomizer.result_all');
      expect(out.text.split(' ').map(int.parse).toSet(), {
        for (var i = 1; i <= 10; i++) i,
      });
    });
    test('größter Bereich', () async {
      final out = await _run('randomizer_integer', {
        'seed': 3,
        'count': 1000,
        'from': -2147483648,
        'to': 2147483647,
      });
      expect(out.labelKey, 'randomizer.result');
      expect(out.text.split(' '), hasLength(1000));
    });
  });

  group('Buchstaben', () {
    test('Schreibweise', () async {
      Future<String> letters(String letterCase, String alphabet) async =>
          (await _run('randomizer_letter', {
            'seed': 5,
            'count': 1000,
            'case': letterCase,
            'alphabet': alphabet,
          })).text;
      expect(await letters('capital', 'az'), matches(r'^[A-Z]+$'));
      expect(await letters('small', 'az'), matches(r'^[a-z]+$'));
      expect(await letters('both', 'az'), matches('[a-z][A-Z]'));
      // Das ß wird nicht zu SS.
      expect(await letters('capital', 'de'), contains('ẞ'));
      expect(await letters('small', 'de'), contains('ß'));
    });
    test('ohne Wiederholung ist jeder Buchstabe einmal dabei', () async {
      final out = await _run('randomizer_letter', {
        'seed': 5,
        'count': 52,
        'case': 'both',
        'repeat': false,
      });
      expect(out.labelKey, 'randomizer.result');
      expect(out.text.split('').toSet(), hasLength(52));
    });
    test('Summen zählen CH als einen Buchstaben', () async {
      final output = await runOk('randomizer_letter', {
        'seed': 5,
        'count': 29,
        'alphabet': 'es',
        'repeat': false,
      });
      final common =
          (output as SectionsOutput).sections[1].output as TableOutput;
      expect(common.rows.first.last, '435'); // 1 + 2 + … + 29
      expect(randomizerAlphabets['es'], hasLength(29));
    });
  });
}
