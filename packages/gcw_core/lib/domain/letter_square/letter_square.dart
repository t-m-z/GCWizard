/// Buchstabenquadrat (Polybios) mit 5x5 oder 6x6 Feldern (ARC-027), Grundlage
/// von Polybios, Playfair, ADFGVX, Bifid und Klopfcode.
library;

import '../../src/output.dart';

const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _digits = '0123456789';

/// Auswahl aus `squareMergeField` → Buchstabe, der im 5x5-Quadrat fehlt, und
/// sein Ersatz im Text.
const _merges = {
  'j_i': ('J', 'I'),
  'c_k': ('C', 'K'),
  'w_vv': ('W', 'VV'),
  'no_q': ('Q', ''),
};

final class LetterSquare {
  const LetterSquare._(this.size, this.letters, this.merge);

  /// Zuerst die Zeichen aus [key], jedes einmal, dann die übrigen in der
  /// Reihenfolge [order] (`squareOrderField`), bis das Quadrat voll ist. Bei
  /// [size] 5 fehlt der Buchstabe aus [merge], auch wenn er in [key] steht.
  factory LetterSquare({
    required int size,
    String key = '',
    String order = 'az09',
    String merge = 'j_i',
  }) {
    String reversed(String text) => text.split('').reversed.join();
    final rest = switch (order) {
      'za90' => reversed(_letters) + reversed(_digits),
      '09az' => _digits + _letters,
      '90za' => reversed(_digits) + reversed(_letters),
      _ => _letters + _digits,
    };
    var all = key.toUpperCase().replaceAll(RegExp(r'\s'), '') + rest;
    if (size == 5) {
      // Ziffern füllen das kleine Quadrat nur, wenn der Schlüssel sie nennt.
      all = all.substring(0, all.length - rest.length);
      all += rest.replaceAll(RegExp(r'\d'), '');
      all = all.replaceAll(_merges[merge]!.$1, '');
    }
    return LetterSquare._(
      size,
      all.split('').toSet().take(size * size).join(),
      merge,
    );
  }

  final int size;

  /// Alle Zeichen, Zeile für Zeile.
  final String letters;
  final String merge;

  /// Großbuchstaben, bei 5x5 mit ersetztem Buchstaben.
  String prepare(String text) {
    text = text.toUpperCase();
    if (size != 5) return text;
    final (from, to) = _merges[merge]!;
    return text.replaceAll(from, to);
  }

  /// Zeile und Spalte jedes Zeichens; was nicht im Quadrat steht, entfällt.
  List<(int, int)> positions(String text) => [
    for (final char in prepare(text).split(''))
      if (char.isNotEmpty && letters.contains(char))
        (letters.indexOf(char) ~/ size, letters.indexOf(char) % size),
  ];

  String at(int row, int column) => letters[row * size + column];

  /// Als Text in Festbreite, mit den Beschriftungen der Zeilen und Spalten.
  String grid(String rows, String columns) => [
    '  | ${columns.split('').join(' ')}',
    '--+${'-' * (2 * size)}',
    for (var row = 0; row < size; row++)
      '${rows[row]} | ${[for (var column = 0; column < size; column++) at(row, column)].join(' ')}',
  ].join('\n');
}

/// Ergebnis mit dem Quadrat darunter.
SectionsOutput squareResult(String text, String grid) => SectionsOutput([
  (labelKey: 'square.text', output: TextOutput(text)),
  (labelKey: 'square.grid', output: TextOutput(grid)),
]);
