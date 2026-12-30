/// Aus einem Text mit zwei Zeichen werden Zeilen aus hellen und dunklen
/// Kästchen.
library;

import 'dart:math';

/// So hoch wird ein Text ohne Zeilenumbruch, ein Strichcode zum Beispiel.
const _barHeight = 51;

/// Die beiden Zeichen des Codes, erst hell, dann dunkel. Bei mehr als zwei
/// Zeichen zählen die häufigsten, das häufigste ist hell; ein Leerzeichen
/// trennt dann nur.
(String, String)? codeSigns(String input) {
  final counts = <String, int>{};
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    if (!'\r\n\t'.contains(char)) counts[char] = (counts[char] ?? 0) + 1;
  }
  if (counts.length > 2) counts.remove(' ');
  if (counts.length < 2) return null;
  final signs = counts.keys.toList();
  if (signs.length == 2) {
    signs.sort();
  } else {
    signs.sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : b.compareTo(a);
    });
  }
  return (signs[0], signs[1]);
}

String _withoutLastBreaks(String text) =>
    text.replaceFirst(RegExp(r'[\r\n]+$'), '');

/// Zeilen aus 0 (hell) und 1 (dunkel), alle gleich lang.
List<List<int>> cellsFromText(
  String input, {
  required (String, String) signs,
  required String layout,
  required int count,
  required bool invert,
}) {
  final (light, dark) = signs;
  List<int> read(String text) => [
    for (final rune in text.runes)
      if (String.fromCharCode(rune) case final char
          when char == light || char == dark)
        (char == dark) == invert ? 0 : 1,
  ];
  final List<List<int>> lines;
  if (layout == 'lines') {
    lines = [
      for (final line in _withoutLastBreaks(input).split(RegExp(r'\r?\n')))
        read(line),
    ];
    if (lines.length == 1) {
      return [for (var i = 0; i < _barHeight; i++) lines.single];
    }
  } else {
    final cells = read(input);
    final width = switch (layout) {
      'rows' => (cells.length / count).ceil(),
      'columns' => count,
      _ => sqrt(cells.length).ceil(),
    };
    lines = [
      for (var i = 0; i < cells.length; i += width)
        cells.sublist(i, min(i + width, cells.length)),
    ];
  }
  final width = lines.map((line) => line.length).reduce(max);
  return [
    for (final line in lines)
      [...line, for (var i = line.length; i < width; i++) 0],
  ];
}
