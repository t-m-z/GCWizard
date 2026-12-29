/// Die Pyramide als Text und als Zeichnung.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/board_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/board_field.dart';
import 'pyramid.dart';

/// Stellen eines eingegebenen Steins.
const _digits = 5;

final _space = RegExp(r'[\s,;|]+');

/// Die Steine in [text], eine Zeile je Reihe. Ohne Zeilenumbruch stehen sie von
/// der Spitze an hintereinander.
List<List<String>> _lines(String text, int rows) {
  final lines = [
    for (final line in text.trim().split('\n'))
      [
        for (final word in line.split(_space))
          if (word.isNotEmpty) word,
      ],
  ];
  if (lines.length > 1) return lines;
  final words = lines.single;
  return [
    for (var row = 0; row < rows; row++)
      words.skip(row * (row + 1) ~/ 2).take(row + 1).toList(),
    if (words.length > rows * (rows + 1) ~/ 2)
      words.sublist(rows * (rows + 1) ~/ 2),
  ];
}

/// Die Pyramide oder die Stelle, die nicht passt. Eine kürzere Zeile ist erlaubt,
/// eine längere nicht.
({Pyramid pyramid, String? unreadable}) readPyramid(String text, int rows) {
  final pyramid = [
    for (var row = 0; row < rows; row++) List<int?>.filled(row + 1, null),
  ];
  for (final (row, words) in _lines(text, rows).indexed) {
    for (final (i, word) in words.indexed) {
      if (word == '.' || word == '?' || word == '_') continue;
      final value = RegExp('^[0-9]{1,$_digits}\$').hasMatch(word)
          ? int.parse(word)
          : null;
      if (value == null || row >= rows || i > row) {
        return (pyramid: pyramid, unreadable: word);
      }
      pyramid[row][i] = value;
    }
  }
  return (pyramid: pyramid, unreadable: null);
}

String writePyramid(List<List<Object?>> pyramid) =>
    [for (final row in pyramid) row.map((value) => value ?? '.').join(' ')]
        .join('\n');

BoardInput pyramidInput(int rows) => BoardInput(
  cells: [
    for (var row = 0; row < rows; row++)
      for (var i = 0; i <= row; i++) _name(row, i),
  ],
  read: (text) => [
    for (final row in readPyramid(text, rows).pyramid)
      for (final value in row) value?.toString(),
  ],
  write: (values) => writePyramid(_rows(values, rows)),
  scene: (values, {selected}) =>
      pyramidScene(_rows(values, rows), selected: selected),
  keys: const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
  maxLength: _digits,
);

List<List<String?>> _rows(List<String?> values, int rows) => [
  for (var row = 0; row < rows; row++)
    values.sublist(row * (row + 1) ~/ 2, (row + 1) * (row + 2) ~/ 2),
];

String _name(int row, int i) => 'r${row + 1}c${i + 1}';

/// Steine doppelt so breit wie hoch. [given] färbt vorgegebene Steine anders.
PainterScene pyramidScene(
  List<List<Object?>> pyramid, {
  String? selected,
  Pyramid? given,
}) {
  const width = 2.0, line = 0.06;
  final rows = pyramid.length;
  // Alle Zahlen gleich groß, so dass die längste passt.
  final longest = [
    for (final row in pyramid)
      for (final value in row) '${value ?? ''}'.length,
  ].reduce(max);
  final size = min(0.6, 1.7 / 0.6 / max(1, longest));
  return PainterScene(rows * width + line, rows + line, [
    for (var row = 0; row < rows; row++)
      for (var i = 0; i <= row; i++) ...[
        for (final (x, y) in [
          ((rows - 1 - row) * width / 2 + i * width, row),
        ]) ...[
          PainterPolygon(
            rectOutline(x, y.toDouble(), width + line, 1 + line),
            color: boardLine,
          ),
          PainterPolygon(
            rectOutline(x + line, y + line, width - line, 1 - line),
            id: _name(row, i),
            color: selected == _name(row, i) ? boardSelected : boardPaper,
            tone: toneOf(selected == _name(row, i)),
          ),
          if (pyramid[row][i] case final value?)
            PainterText(
              x + (width + line) / 2,
              y + (1 + line) / 2,
              '$value',
              size: size,
              color: given == null || given[row][i] != null
                  ? boardGiven
                  : boardSolved,
            ),
        ],
      ],
  ]);
}
