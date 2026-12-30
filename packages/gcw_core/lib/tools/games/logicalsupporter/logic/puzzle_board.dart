/// Raster des Rätsels: Zeichnung und Eingabe durch Antippen.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/board_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/board_field.dart';
import 'logic_puzzle.dart';
import 'relation.dart';

/// Abstand zwischen zwei Blöcken.
const _gap = 0.4;

/// Längere Namen sind abgeschnitten.
const _maxName = 10;

const _textSize = 0.62, _letterWidth = 0.6 * _textSize;

const _derived = 0xFF78909C, _line = 0xFF90A4AE;

/// Namen aus Zeilen mit Kommas. Wo einer fehlt, steht der Code des Elements.
List<List<String>> readNames(String text, int categories, int items) {
  final lines = text.split(RegExp(r'\r?\n'));
  return completeNames(
    [for (final line in lines) line.split(RegExp(r'[,;\t]'))],
    categories,
    items,
  );
}

List<List<String>> completeNames(
  List<List<String>> names,
  int categories,
  int items,
) => [
  for (var category = 0; category < categories; category++)
    [
      for (var item = 0; item < items; item++)
        switch (names.elementAtOrNull(category)?.elementAtOrNull(item)) {
          final name? when name.trim().isNotEmpty => name.trim(),
          _ => codeOf((category: category, item: item)),
        },
    ],
];

/// Kategorien der Spalten von links: die erste, dann rückwärts von hinten. So
/// entsteht die übliche Treppe.
List<int> _columns(int categories) => [
  0,
  for (var category = categories - 1; category > 1; category--) category,
];

/// Alle Kästchen: Paare von Elementen, das der kleineren Kategorie vorn.
Iterable<({Item first, Item second, double x, double y})> _places(
  int categories,
  int items,
) sync* {
  for (final (block, column) in _columns(categories).indexed) {
    // Zeilen sind die Kategorien 1, 2, 3 …; in Spalte c fehlen die ab c.
    final rows = column == 0 ? categories - 1 : column - 1;
    for (var row = 1; row <= rows; row++) {
      for (var y = 0; y < items; y++) {
        for (var x = 0; x < items; x++) {
          final across = (category: column, item: x);
          final down = (category: row, item: y);
          yield (
            first: column < row ? across : down,
            second: column < row ? down : across,
            x: block * (items + _gap) + x,
            y: (row - 1) * (items + _gap) + y,
          );
        }
      }
    }
  }
}

PainterScene puzzleScene(LogicPuzzle puzzle, List<List<String>> names) {
  final LogicPuzzle(:categories, :items) = puzzle;
  String short(String name) =>
      name.length > _maxName ? '${name.substring(0, _maxName - 1)}…' : name;
  double room(Iterable<int> shown) =>
      _letterWidth *
          shown
              .expand((category) => names[category])
              .map((name) => short(name).length)
              .reduce(max) +
      0.5;
  final columns = _columns(categories);
  final left = room([for (var row = 1; row < categories; row++) row]);
  final top = room(columns);
  final side = (categories - 1) * (items + _gap) - _gap;
  final user = {
    for (final relation in puzzle.given) (relation.first, relation.second),
  };
  final width = left + side + 0.2, height = top + side + 0.2;
  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: boardPaper),
    for (var row = 1; row < categories; row++)
      for (var item = 0; item < items; item++)
        PainterText(
          left / 2,
          top + (row - 1) * (items + _gap) + item + 0.5,
          short(names[row][item]),
          size: _textSize,
          color: boardGiven,
        ),
    for (final (block, column) in columns.indexed)
      for (var item = 0; item < items; item++)
        PainterText(
          left + block * (items + _gap) + item + 0.5,
          top / 2,
          short(names[column][item]),
          size: _textSize,
          vertical: true,
          color: boardGiven,
        ),
    for (final (:first, :second, :x, :y) in _places(categories, items))
      ..._cell(
        puzzle.together(first, second),
        '${codeOf(first)} ${codeOf(second)}',
        left + x,
        top + y,
        user.contains((first, second)) ? boardSolved : _derived,
      ),
  ]);
}

List<PainterShape> _cell(
  bool? together,
  String name,
  double x,
  double y,
  int color,
) => [
  PainterPolygon(
    rectOutline(x, y, 1, 1),
    id: name,
    tone: toneOf(together ?? false),
    color: _line,
  ),
  PainterPolygon(
    rectOutline(x + 0.03, y + 0.03, 0.94, 0.94),
    color: boardPaper,
  ),
  if (together != null)
    PainterPolygon(rectOutline(x + 0.2, y + 0.43, 0.6, 0.14), color: color),
  if (together ?? false)
    PainterPolygon(rectOutline(x + 0.43, y + 0.2, 0.14, 0.6), color: color),
];

/// Antippen geht reihum: gehört nicht dazu, gehört dazu, offen. Was einen
/// Widerspruch ergäbe, wird ausgelassen.
BoardInput puzzleInput(
  int categories,
  int items,
  String names,
  String current,
) {
  LogicPuzzle read(String text) =>
      LogicPuzzle(categories, items, readRelations(text).relations);
  final pairs = {
    for (final (:first, :second, x: _, y: _) in _places(categories, items))
      '${codeOf(first)} ${codeOf(second)}': (first, second),
  };
  return BoardInput(
    cells: pairs.keys.toList(),
    read: (text) => List.filled(pairs.length, null),
    write: (values) => throw UnsupportedError('toggled'),
    helperKey: 'logicalsupporter.helper',
    wide: true,
    scene: (_, {selected}) =>
        puzzleScene(read(current), readNames(names, categories, items)),
    toggled: (text, name) {
      final (first, second) = pairs[name]!;
      final puzzle = read(text);
      final others = <Relation>[];
      bool? own;
      for (final relation in puzzle.given) {
        if (relation.first == first && relation.second == second) {
          own = relation.together;
        } else {
          others.add(relation);
        }
      }
      final shown = puzzle.together(first, second);
      for (final together in switch (own) {
        // Eine Folgerung wird erst zur eigenen Angabe.
        null => [shown ?? false, true],
        false => [true],
        true => const <bool>[],
      }) {
        final next = [
          ...others,
          (first: first, second: second, together: together),
        ];
        if (LogicPuzzle(categories, items, next).contradiction == null) {
          return relationsText(next);
        }
      }
      return relationsText(others);
    },
  );
}
