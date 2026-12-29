// Quersummen, Teiler und Scrabble: Fälle der alten Tests und die Berichtigungen.
import 'package:gcw_core/domain/crosstotals/crosstotals.dart';
import 'package:gcw_core/domain/scrabble/sets.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

typedef _Case = (List<int> list, Object? expected);

/// Alle Zeilen der Summen-Tabellen: Textschlüssel → Wert.
Map<String, String> _rows(ToolOutput output) => {
  for (final section in (output as SectionsOutput).sections)
    if (section.output case TableOutput(:final rows))
      for (final row in rows) row[0].split('.').last: row[1],
};

String _first(ToolOutput output) =>
    ((output as SectionsOutput).sections.first.output as TextOutput).value;

void main() {
  final cases = <String, (Object? Function(List<int>), List<_Case>)>{
    'sum': (
      sum,
      [
        ([1, 2, 3, 1, 1, 1, 100], 109),
        ([], 0),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -31),
      ],
    ),
    'product': (
      product,
      [
        ([1, 2, 3, 1, 1, 1, 100], 600),
        ([], 0),
        ([891, 589, 1, 2336, 784], 961129483776),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -200),
      ],
    ),
    'crossSum': (
      crossSum,
      [
        ([1, 2, 33, 1, 1, 1, 100], 13),
        ([], 0),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -4),
      ],
    ),
    'crossProduct': (
      crossProduct,
      [
        ([1, 2, 33, 1, 1, 1, 100], 0),
        ([], 0),
        ([1, 0, -1], 0),
        ([-20, -10, -1], 0),
      ],
    ),
    'crossSumIterated': (
      crossSumIterated,
      [
        ([1, 2, 33, 1, 1, 1, 100], 4),
        ([], 0),
        ([891, 589, 1, 2336, 784], 2),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -4),
      ],
    ),
    'crossProductIterated': (
      crossProductIterated,
      [
        ([1, 2, 33, 1, 1, 1, 100], 0),
        ([], 0),
        ([891, 589, 1, 2336, 784], 0),
        ([1, 0, -1], 0),
        ([-20, -10, -1], 0),
      ],
    ),
    'crossSumAlternatedForward': (
      crossSumAlternatedForward,
      [
        ([1, 2, 33, 1, 1, 1, 100], -1),
        ([], 0),
        ([891, 589, 1, 2336, 784], -4),
        ([191, 9191, 9, 19, 1919], -56),
        ([91, 9191, 9, 19, 19191], 56),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
    'crossSumAlternatedBackward': (
      crossSumAlternatedBackward,
      [
        ([1, 2, 33, 1, 1, 1, 100], 1),
        ([], 0),
        ([891, 589, 1, 2336, 784], 4),
        ([191, 9191, 9, 19, 1919], 56),
        ([91, 9191, 9, 19, 19191], -56),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
    'crossProductAlternated': (
      crossProductAlternated,
      [
        ([1, 2, 33, 1, 1, 1, 100], 0),
        ([], 0),
        ([891, 589, 1, 2336, 784], -627056640),
        ([191, 9191, 9, 19, 1919], -4782969),
        ([91, 9191, 9, 19, 19191], -4782969),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
    'sumAlternatedBackward': (
      sumAlternatedBackward,
      [
        ([1, 2, 33, 1, 1, 1, 100], 131),
        ([], 0),
        ([891, 589, 1, 2336, 784], -1249),
        ([191, 9191, 9, 19, 1919, 1], 7092),
        ([91, 9191, 9, 19, 19191, 9], -10072),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -11),
      ],
    ),
    'sumAlternatedForward': (
      sumAlternatedForward,
      [
        ([1, 2, 33, 1, 1, 1, 100], 131),
        ([], 0),
        ([891, 589, 1, 2336, 784], -1249),
        ([191, 9191, 9, 19, 1919, 1], -7092),
        ([91, 9191, 9, 19, 19191, 9], 10072),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -11),
      ],
    ),
    'productAlternated': (
      productAlternated,
      [
        ([1, 2, 33, 1, 1, 1, 100], -6600),
        ([], 0),
        ([891, 589, 1, 2336, 784], 961129483776),
        ([191, 9191, 9, 19, 1919, 1], -576059334669),
        ([91, 9191, 9, 19, 19191, 9], -24702470179569),
        ([1, 0, -1], 0),
        ([-20, -10, -1], 200),
      ],
    ),
    'sumCrossSum': (
      (l) => crossSumOf(sum(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 13),
        ([], 0),
        ([891, 589, 1, 2336, 784], 11),
        ([191, 9191, 9, 19, 1919, 1], 8),
        ([91, 9191, 9, 19, 19191, 9], 16),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -4),
      ],
    ),
    'productCrossSum': (
      (l) => crossSumOf(product(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 12),
        ([], 0),
        ([891, 589, 1, 2336, 784], 63),
        ([191, 9191, 9, 19, 1919, 1], 63),
        ([91, 9191, 9, 19, 19191, 9], 63),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -2),
      ],
    ),
    'sumCrossSumIterated': (
      (l) => crossSumIteratedOf(sum(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 4),
        ([], 0),
        ([891, 589, 1, 2336, 784], 2),
        ([191, 9191, 9, 19, 1919, 1], 8),
        ([91, 9191, 9, 19, 19191, 9], 7),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -4),
      ],
    ),
    'productCrossSumIterated': (
      (l) => crossSumIteratedOf(product(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 3),
        ([], 0),
        ([891, 589, 1, 2336, 784], 9),
        ([191, 9191, 9, 19, 1919, 1], 9),
        ([91, 9191, 9, 19, 19191, 9], 9),
        ([1, 0, -1], 0),
        ([-20, -10, -1], -2),
      ],
    ),
    'sumCrossSumAlternatedForward': (
      (l) => crossSumAlternatedForwardOf(l, sum(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 7),
        ([], 0),
        ([891, 589, 1, 2336, 784], -3),
        ([191, 9191, 9, 19, 1919, 1], 0),
        ([91, 9191, 9, 19, 19191, 9], -2),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
    'sumCrossSumAlternatedBackward': (
      (l) => crossSumAlternatedBackwardOf(l, sum(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 7),
        ([], 0),
        ([891, 589, 1, 2336, 784], 3),
        ([191, 9191, 9, 19, 1919, 1], 0),
        ([91, 9191, 9, 19, 19191, 9], -2),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
    'productCrossSumAlternatedForward': (
      (l) => crossSumAlternatedForwardOf(l, product(l)),
      [
        ([1, 2, 33, 1, 1, 1, 100], 0),
        ([], 0),
        ([891, 589, 1, 2336, 784], -11),
        ([191, 9191, 9, 19, 1919, 1], -5),
        ([91, 9191, 9, 19, 19191, 9], 5),
        ([1, 0, -1], null),
        ([-20, -10, -1], null),
      ],
    ),
  };
  for (final MapEntry(key: name, value: (function, list)) in cases.entries) {
    test('$name wie in der alten App', () {
      for (final (input, expected) in list) {
        expect('${function(input)}', '$expected', reason: '$input');
      }
    });
  }

  test('iteriertes Querprodukt auch für negative Zahlen', () {
    // Alte App: bricht nach dem ersten Schritt ab (-81).
    expect(crossProductIterated([-99]), BigInt.from(-8));
  });

  test('Buchstaben und Ziffern zählen', () {
    expect(countLetters('Größe 12 Éa'), 7);
    expect(countDigits('Größe 12 Éa'), 2);
    expect(countDistinctCharacters('ANNA'), 2);
  });

  group('Quersumme', () {
    test('eine Zahl', () async {
      final rows = _rows(await runOk('crosssum_crosssum', {'number': 987}));
      expect(rows['sum_crosssum'], '24');
      expect(rows['sum_crosssum_iterated'], '6');
      expect(rows['sum_crosssum_alternated_back'], '8');
      expect(rows['crossproduct'], '504');
      expect(rows, isNot(contains('sum')));
    });
    test('negativ: alternierend ist nicht definiert', () async {
      final rows = _rows(await runOk('crosssum_crosssum', {'number': -42}));
      expect(rows['sum_crosssum'], '-6');
      expect(rows['crosssum_alternated_back'], '–');
    });
  });

  group('Teiler', () {
    test('Liste und Summen', () async {
      for (final (number, divisors) in [
        (1, '1'),
        (2, '1 2'),
        (10, '1 2 5 10'),
        (24, '1 2 3 4 6 8 12 24'),
        (36, '1 2 3 4 6 9 12 18 36'),
      ]) {
        expect(_first(await runOk('divisor', {'number': number})), divisors);
      }
      final rows = _rows(await runOk('divisor', {'number': 24}));
      expect(rows['sum'], '60');
      expect(rows['count_numbers'], '8');
      expect(rows['average'], '7.5');
      expect(rows['product'], '331776');
    });
    test('ohne Summen nur die Liste', () async {
      final out = await runOk('divisor', {'number': 10, 'sums': false});
      expect((out as TextOutput).value, '1 2 5 10');
    });
    test('0 hat keine endliche Teilerliste', () async {
      expect(
        (await runErr('divisor', {'number': 0})).code,
        'error_field_range',
      );
    });
  });

  group('Scrabble', () {
    test('Steine wie in der alten App', () async {
      for (final (input, version, expected) in [
        ('', 'klingon', ''),
        (' ', 'klingon', '0'),
        ('t', 'klingon', '4'),
        ('tl', 'klingon', '4 3'),
        ('tlh', 'klingon', '8'),
        ('tlht', 'klingon', '8 4'),
        ('tlhtl', 'klingon', '8 4 3'),
        ('tlhtlh', 'klingon', '8 8'),
        ('m', 'klingon', '2'),
        ('mt', 'klingon', '2 4'),
        ('mtl', 'klingon', '2 4 3'),
        ('mtlh', 'klingon', '2 8'),
        ('mtlhm', 'klingon', '2 8 2'),
        ('mtlhmt', 'klingon', '2 8 2 4'),
        ('mtlhmtl', 'klingon', '2 8 2 4 3'),
        ('mtlhmtlh', 'klingon', '2 8 2 8'),
        ('mg', 'klingon', '2 □'),
        ('mgh', 'klingon', '2 3'),
        ('mght', 'klingon', '2 3 4'),
        ('mghtl', 'klingon', '2 3 4 3'),
        ('mghtlh', 'klingon', '2 3 8'),
        ('mghtlhg', 'klingon', '2 3 8 □'),
        ('mghtlhgh', 'klingon', '2 3 8 3'),
        ('A', 'de_gender', '1'),
        ('A*', 'de_gender', '1 □'),
        ('A*I', 'de_gender', '1 □ 1'),
        ('A*IN', 'de_gender', '1 10'),
        ('A*INA', 'de_gender', '1 10 1'),
        ('A*IN*', 'de_gender', '1 10 □'),
        ('A*IN*I', 'de_gender', '1 10 □ 1'),
        ('A*IN*IN', 'de_gender', '1 10 10'),
      ]) {
        final out = await runOk('scrabble', {
          'input': input,
          'version': version,
        });
        expect(_first(out), expected, reason: '$version $input');
      }
    });
    test('berichtigte Werte', () {
      expect(scrabbleSets['en']!.tiles['F'], (4, 2));
      expect(scrabbleSets['fr']!.tiles['B'], (3, 2));
      expect(scrabbleSets['fr']!.tiles['C'], (3, 2));
      expect(scrabbleSets['de_1955_1987']!.tiles['G'], (2, 3));
      expect(scrabbleSets['sv']!.tiles['Ä'], (3, 2));
      expect(scrabbleSets['sv']!.tiles['Ö'], (4, 2));
      expect(scrabbleSets['fi']!.tiles['W'], (8, 1));
    });
    test('Anzahl der Steine je Ausgabe', () {
      final totals = {
        for (final MapEntry(:key, :value) in scrabbleSets.entries)
          key: value.tiles.entries
              .where((e) => e.key != 'ɪ') // derselbe Stein wie `I`
              .fold(0, (sum, e) => sum + e.value.$2),
      };
      expect(totals, {
        'en': 100,
        'en_super': 200,
        'de': 102,
        'de_gender': 103,
        'de_1955': 100,
        'de_1955_1987': 119,
        'de_north_america': 100,
        'nl': 102,
        'fr': 102,
        'es': 100,
        'es_north_america': 103,
        'it': 120,
        'cs': 100,
        'sk': 112,
        'sk_until_2013': 100,
        'ga': 100,
        'pl': 100,
        'pl_until_2000': 100,
        'pt': 120,
        'fi': 101,
        'sv': 100,
        'klingon': 100,
      });
    });
    test('Wortgruppen trennen bei Zeichen ohne Stein', () async {
      final values = {'input': 'AB, CD EF', 'calculation': 'groups'};
      final rows = _rows(await runOk('scrabble', values));
      expect(rows['sum_word_value'], '4 10');
      final blank = _rows(
        await runOk('scrabble', {...values, 'break_at_blank': true}),
      );
      expect(blank['sum_word_value'], '4 5 5');
      expect(blank['count_letters'], '2 2 2');
    });
    test('klingonische Kleinbuchstaben zählen in Wortgruppen mit', () async {
      final rows = _rows(
        await runOk('scrabble', {
          'input': 'tlhab',
          'version': 'klingon',
          'calculation': 'groups',
        }),
      );
      expect(rows['sum_word_value'], '12');
      expect(rows['count_characters'], '3');
      expect(rows['count_letters'], '5');
    });
  });
}
