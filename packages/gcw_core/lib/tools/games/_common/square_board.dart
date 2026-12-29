/// Zeichnung eines Bretts aus neun mal neun Quadraten.
library;

import '../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../src/painter_scene.dart';
import 'board_field.dart';

PainterScene squareBoardScene(
  List<String?> values, {
  int? selected,
  int Function(int cell)? colorOf,
}) => PainterScene(9.1, 9.1, [
  PainterPolygon(rectOutline(0, 0, 9.1, 9.1), color: boardPaper),
  for (final (cell, value) in values.indexed) ...[
    PainterPolygon(
      rectOutline(cell % 9 + 0.05, cell ~/ 9 + 0.05, 1, 1),
      id: 'r${cell ~/ 9 + 1}c${cell % 9 + 1}',
      color: cell == selected ? boardSelected : boardPaper,
      tone: toneOf(cell == selected),
    ),
    if (value != null)
      PainterText(
        cell % 9 + 0.55,
        cell ~/ 9 + 0.55,
        value,
        size: 0.7,
        color: colorOf?.call(cell) ?? boardGiven,
      ),
  ],
  for (var i = 0; i <= 9; i++)
    for (final width in [i % 3 == 0 ? 0.1 : 0.025]) ...[
      PainterPolygon(
        rectOutline(i + 0.05 - width / 2, 0, width, 9.1),
        color: boardLine,
      ),
      PainterPolygon(
        rectOutline(0, i + 0.05 - width / 2, 9.1, width),
        color: boardLine,
      ),
    ],
]);
