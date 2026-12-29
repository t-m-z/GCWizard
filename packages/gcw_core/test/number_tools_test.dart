// Primzahlen, ggT und kgV, Kaprekar, Kombinatorik, Quersummen in Bereichen und
// „Schau und sprich“: Fälle der alten Tests und die Berichtigungen.
import 'package:gcw_core/domain/combinatorics/combinatorics.dart';
import 'package:gcw_core/domain/crosstotals/range.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Alle Texte des Ergebnisses der Reihe nach.
List<String> _parts(ToolOutput output) => switch (output) {
  SectionsOutput(:final sections) => [
    for (final section in sections) ..._parts(section.output),
  ],
  TableOutput(:final rows) => [for (final row in rows) row.join('|')],
  _ => [output.copy!],
};

Future<List<String>> _run(String id, Map<String, Object?> values) async =>
    _parts(await runOk(id, values));

Future<String> _code(String id, Map<String, Object?> values) async =>
    (await runErr(id, values)).code;

void main() {
  group('Primzahlen', () {
    const isPrime = {
      '-7': false,
      '0': false,
      '1': false,
      '2': true,
      '1000003': true,
      '9007199254740993': false,
      '18446744073709551557': true,
      '170 141 183 460 469 231 731 687 303 715 884 105 727': true,
    };
    for (final MapEntry(key: number, value: prime) in isPrime.entries) {
      test('$number prim: $prime', () async {
        expect(await _run('primes_isprime', {'number': number}), [
          prime ? 'primes_isprime.prime' : 'primes_isprime.not_prime',
        ]);
      });
    }

    const factors = {
      '1': ['1', '1'],
      '2': ['2', '2'],
      '42': ['2 3 7', '2 · 3 · 7'],
      '12': ['2 2 3', '2^2 · 3'],
      '1000000016000000063': [
        '1000000007 1000000009',
        '1000000007 · 1000000009',
      ],
      '18446744073709551617': [
        '274177 67280421310721',
        '274177 · 67280421310721',
      ],
    };
    for (final MapEntry(key: number, value: expected) in factors.entries) {
      test('Faktoren von $number', () async {
        expect(
          await _run('primes_integerfactorization', {'number': number}),
          expected,
        );
      });
    }

    const nearest = {
      '-100': '2',
      '1': '2',
      '3': '3',
      '4': '3 5',
      '100000': '100003',
      '224740': '224737 224743',
      '350008': '350003',
      '84542': '84533 84551',
      '1000001': '1000003',
      '1000000000000': '999999999989',
    };
    for (final MapEntry(key: number, value: expected) in nearest.entries) {
      test('nächste zu $number', () async {
        expect(await _run('primes_nearestprime', {'number': number}), [
          expected,
        ]);
      });
    }

    const positions = {
      1: 2,
      12345: 132241,
      42000: 506131,
      77777: 989999,
      78499: 1000003,
    };
    for (final MapEntry(key: position, value: prime) in positions.entries) {
      test('$position. Primzahl', () async {
        expect(await _run('primes_nthprime', {'position': position}), [
          '$prime',
        ]);
        expect(await _run('primes_primeindex', {'number': prime}), [
          '$position',
        ]);
      });
    }

    test('ungültige Eingaben', () async {
      expect(
        await _code('primes_primeindex', {'number': 42}),
        'error_primes_not_prime',
      );
      expect(
        await _code('primes_isprime', {'number': '1.5'}),
        'error_whole_number',
      );
      expect(
        await _code('primes_isprime', {'number': '1' * 501}),
        'error_whole_number_length',
      );
      expect(
        await _code('primes_integerfactorization', {'number': '0'}),
        'error_whole_number_min',
      );
    });
  });

  group('ggT und kgV', () {
    const cases = {
      '24 36': ['12', '72'],
      '24, 36; 18': ['6', '72'],
      '-2 -3': ['1', '6'],
      '-4 6': ['2', '12'],
      '0 5': ['5', '0'],
      '0 0': ['0', '0'],
      '7': ['7', '7'],
      '-7': ['7', '7'],
      '4294967296 4294967297 3': ['1', '55340232234013556736'],
    };
    for (final MapEntry(key: numbers, value: expected) in cases.entries) {
      test(numbers, () async {
        expect(await _run('gcd', {'numbers': numbers}), [expected[0]]);
        expect(await _run('lcm', {'numbers': numbers}), [expected[1]]);
      });
    }

    test('keine Zahlen', () async {
      expect(await _code('gcd', {'numbers': '12 x'}), 'error_whole_number');
      expect(await _code('lcm', {'numbers': ', ;'}), 'error_whole_number');
    });
  });

  group('Kaprekar', () {
    test('1459 braucht drei Schritte', () async {
      expect(await _run('kaprekar', {'number': 1459}), [
        '3',
        '8082 8532 6174',
        '9541|1459|8082',
        '8820|0288|8532',
        '8532|2358|6174',
      ]);
    });
    test('6174 ist schon da', () async {
      expect(await _run('kaprekar', {'number': 6174}), ['0']);
    });
    test(
      'jede Zahl mit verschiedenen Ziffern kommt in 7 Schritten an',
      () async {
        for (var number = 1; number <= 9999; number++) {
          if (number % 1111 == 0) {
            expect(
              await _code('kaprekar', {'number': number}),
              'error_kaprekar_same_digits',
            );
          } else {
            final steps = (await _run('kaprekar', {'number': number})).first;
            expect(int.parse(steps), lessThanOrEqualTo(7));
          }
        }
      },
    );
  });

  group('Kombinatorik', () {
    Future<List<String>> run(String kind, String input, {bool all = false}) =>
        _run('combinatorics_$kind', {'input': input, 'duplicates': all});

    test('Permutation', () async {
      expect(await run('permutation', '122'), ['3', '122 212 221']);
      expect(await run('permutation', '122', all: true), [
        '6',
        '122 122 212 212 221 221',
      ]);
      expect(await run('permutation', 'ABC'), ['6', 'ABC ACB BAC BCA CAB CBA']);
      expect(await run('permutation', '😀a'), ['2', 'a😀 😀a']);
      expect((await run('permutation', '1234567'))[0], '5040');
    });

    test('Kombination', () async {
      expect(await run('combination', 'AbbC'), [
        '11',
        'A b C Ab AC bb bC Abb AbC bbC AbbC',
      ]);
      expect(await run('combination', 'AbbC', all: true), [
        '15',
        'A b b C Ab Ab AC bb bC bC Abb AbC AbC bbC AbbC',
      ]);
    });

    test('permutierte Kombination zählt nichts doppelt', () async {
      expect(await run('combinationpermutation', 'ABA'), [
        '8',
        'A|A',
        'B|B',
        'AA|AA',
        'AB|AB BA',
        'ABA|AAB ABA BAA',
      ]);
      expect(
        (await run('combinationpermutation', 'ABA', all: true)).first,
        '15',
      );
    });

    test('zu lang oder leer', () async {
      for (final (kind, max) in [
        ('permutation', 7),
        ('combination', 12),
        ('combinationpermutation', 6),
      ]) {
        await run(kind, 'x' * max);
        final error = await runErr('combinatorics_$kind', {
          'input': 'x' * (max + 1),
        });
        expect(error.code, 'error_combinatorics_length');
        expect(error.fields['max'], max);
      }
      expect(combinatoricsCharacters('', max: 3), isA<Err<List<String>>>());
    });
  });

  group('Quersummen in Bereichen', () {
    test('Quersumme und einstellige Quersumme', () {
      for (var number = -2000; number <= 2000; number++) {
        var root = number;
        while (root.abs() > 9) {
          root = digitSum(root);
        }
        expect(digitalRoot(number), root);
      }
      expect(digitSum(-123), -6);
    });

    test('Suche, auch mit vertauschten Grenzen', () async {
      for (final (start, end) in [(0, 100), (100, 0)]) {
        expect(
          await _run('crosssum_range', {
            'expected': 1,
            'start': start,
            'end': end,
          }),
          ['3', '1\n10\n100'],
        );
      }
      expect(
        await _run('crosssum_range_iterated', {
          'expected': 1,
          'start': 0,
          'end': 30,
        }),
        ['4', '1\n10\n19\n28'],
      );
      expect(await _run('crosssum_range', {'expected': 50}), ['0']);
    });

    test('sehr viele Treffer', () async {
      final output = await _run('crosssum_range_iterated', {
        'expected': 9,
        'start': 1,
        'end': 100000,
      });
      expect(output[0], '11111');
      expect(output[1].split('\n'), hasLength(10000));
    });

    test('Häufigkeiten in beiden Reihenfolgen', () async {
      const range = {'start': 0, 'end': 12};
      expect(await _run('crosssum_range_frequency', range), [
        '0|1', '1|2', '2|2', '3|2', '4|1', '5|1', '6|1', '7|1', '8|1', '9|1', //
      ]);
      expect(
        (await _run('crosssum_range_frequency', {
          ...range,
          'sort': 'frequency',
        })).take(4),
        ['1|2', '2|2', '3|2', '0|1'],
      );
      expect(
        (await _run('crosssum_range_iterated_frequency', {
          'start': 1,
          'end': 90,
        })),
        [for (var i = 1; i <= 9; i++) '$i|10'],
      );
    });

    test('zu großer Bereich', () async {
      expect(
        await _code('crosssum_range_frequency', {'end': 10000000}),
        'error_crosssum_range_length',
      );
    });
  });

  group('Schau und sprich', () {
    test('beschreiben', () async {
      expect(await runText('AAA6688833'), '3A263823');
      expect(await runText('1', count: 5), '11\n21\n1211\n111221\n312211');
      expect(await runText('A A'), '2A');
      expect(await runText('A A', ignoreSpaces: false), '1A1 1A');
      expect(await runText('x' * 11), '9x2x');
      expect(await runText('😀😀'), '2😀');
    });

    test('zurück', () async {
      Future<String> back(String input) async => (await runOk('look_and_say', {
        'input': input,
        'mode': 'decode',
      })).copy!;
      expect(await back('3A263823'), 'AAA6688833');
      expect(await back('312211'), '111221\n1211\n21\n11\n1');
      expect(await back('22'), '22');
      expect(await back('2😀'), '😀😀');
      for (final input in ['1A1A', 'A', '0A', 'AB']) {
        expect(
          (await runErr('look_and_say', {
            'input': input,
            'mode': 'decode',
          })).code,
          'error_look_and_say',
        );
      }
    });

    test('zu langes Ergebnis', () async {
      expect(
        await _code('look_and_say', {'input': '12' * 1000, 'count': 30}),
        'error_look_and_say_length',
      );
    });
  });
}

Future<String> runText(
  String input, {
  int count = 1,
  bool ignoreSpaces = true,
}) async => (await runOk('look_and_say', {
  'input': input,
  'count': count,
  'ignore_spaces': ignoreSpaces,
})).copy!;
