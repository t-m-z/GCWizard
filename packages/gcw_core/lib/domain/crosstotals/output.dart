/// Die Summen-Tabellen unter dem Ergebnis eines Tools (alte App: „Zeige
/// Summen“).
library;

import '../../src/output.dart';
import 'crosstotals.dart';

/// Zahlen, die zusammen gerechnet werden. [text] ist der Text dazu, wenn sie
/// Buchstabenwerte sind.
final class CrosstotalGroup {
  CrosstotalGroup(this.values, {this.text = ''});

  final List<int> values;
  final String text;

  /// Nur einmal gerechnet: Das Produkt kann Zehntausende Stellen haben.
  late final BigInt _sum = sum(values);
  late final BigInt _product = product(values);
  late final BigInt _productCrossSum = crossSumOf(_product);
}

/// Woher die Zahlen kommen; danach richten sich die gezeigten Zeilen.
enum CrosstotalKind {
  /// Eine einzelne Zahl: Summe, Produkt und Anzahl entfallen.
  number,

  /// Mehrere Zahlen: dazu Anzahl und Durchschnitt.
  numbers,

  /// Buchstabenwerte: dazu Zeichen, Buchstaben und Ziffern des Textes.
  letters,
}

typedef _Row = (String, Object? Function(CrosstotalGroup));

/// Zwei Tabellen: häufige und weitere Berechnungen. Mehrere Gruppen stehen
/// durch Leerzeichen getrennt in einer Zelle.
List<({String labelKey, ToolOutput output})> crosstotalSections(
  List<CrosstotalGroup> groups,
  CrosstotalKind kind,
) {
  final sums = kind != CrosstotalKind.number;
  return [
    (
      labelKey: 'crosstotals.common',
      output: _table(groups, [
        if (kind == CrosstotalKind.numbers) ('crosstotals.sum', (g) => g._sum),
        if (kind == CrosstotalKind.letters)
          ('crosstotals.sum_word_value', (g) => g._sum),
        ('crosstotals.sum_crosssum', (g) => crossSumOf(g._sum)),
        (
          'crosstotals.sum_crosssum_iterated',
          (g) => crossSumIteratedOf(g._sum),
        ),
      ]),
    ),
    (
      labelKey: 'crosstotals.other',
      output: _table(groups, [
        if (kind == CrosstotalKind.numbers) ...[
          ('crosstotals.count_numbers', (g) => g.values.length),
          ('crosstotals.average', (g) => g._sum.toDouble() / g.values.length),
        ],
        if (kind == CrosstotalKind.letters) ...[
          ('crosstotals.count_characters', (g) => g.values.length),
          (
            'crosstotals.count_distinct_characters',
            (g) => countDistinctCharacters(g.text),
          ),
          ('crosstotals.count_letters', (g) => countLetters(g.text)),
          ('crosstotals.count_digits', (g) => countDigits(g.text)),
        ],
        if (sums) ...[
          (
            'crosstotals.sum_alternated_back',
            (g) => sumAlternatedBackward(g.values),
          ),
          (
            'crosstotals.sum_alternated_forward',
            (g) => sumAlternatedForward(g.values),
          ),
        ],
        (
          'crosstotals.sum_crosssum_alternated_back',
          (g) => crossSumAlternatedBackwardOf(g.values, g._sum),
        ),
        (
          'crosstotals.sum_crosssum_alternated_forward',
          (g) => crossSumAlternatedForwardOf(g.values, g._sum),
        ),
        ('crosstotals.crosssum', (g) => crossSum(g.values)),
        ('crosstotals.crosssum_iterated', (g) => crossSumIterated(g.values)),
        (
          'crosstotals.crosssum_alternated_back',
          (g) => crossSumAlternatedBackward(g.values),
        ),
        (
          'crosstotals.crosssum_alternated_forward',
          (g) => crossSumAlternatedForward(g.values),
        ),
        if (sums) ...[
          ('crosstotals.product', (g) => g._product),
          (
            'crosstotals.product_alternated',
            (g) => productAlternated(g.values),
          ),
        ],
        ('crosstotals.product_crosssum', (g) => g._productCrossSum),
        (
          'crosstotals.product_crosssum_iterated',
          (g) => crossSumIteratedOf(g._productCrossSum),
        ),
        (
          'crosstotals.product_crosssum_alternated_back',
          (g) => crossSumAlternatedBackwardOf(g.values, g._product),
        ),
        (
          'crosstotals.product_crosssum_alternated_forward',
          (g) => crossSumAlternatedForwardOf(g.values, g._product),
        ),
        ('crosstotals.crossproduct', (g) => crossProduct(g.values)),
        (
          'crosstotals.crossproduct_iterated',
          (g) => crossProductIterated(g.values),
        ),
        (
          'crosstotals.crossproduct_alternated',
          (g) => crossProductAlternated(g.values),
        ),
      ]),
    ),
  ];
}

TableOutput _table(List<CrosstotalGroup> groups, List<_Row> rows) =>
    TableOutput(
      const ['crosstotals.calculation', 'crosstotals.value'],
      [
        for (final (labelKey, calculate) in rows)
          [labelKey, groups.map((g) => _format(calculate(g))).join(' ')],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    );

/// Höchstens sechs Nachkommastellen; `–` heißt: nicht definiert.
String _format(Object? value) => switch (value) {
  null => '–',
  final double number =>
    number.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), ''),
  _ => '$value',
};
