/// Zeichnung eines Nonogramms mit den Hinweisen am Rand.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/board_field.dart';
import '../../_common/cell_grid.dart';
import 'nonogram.dart';

/// Schriftgröße und Platz je Hinweis.
const _size = 0.8, _digit = 0.5, _gap = 0.5;

PainterScene nonogramScene(CellGrid grid, Hints hints) {
  double widthOf(List<int> line) =>
      line.fold(_gap / 2, (sum, hint) => sum + '$hint'.length * _digit + _gap);
  final left = hints.rows.map(widthOf).fold(0.0, max);
  final top = hints.columns.fold(0, (n, line) => max(n, line.length)) + 0.2;
  final width = left + grid.width + 0.1, height = top + grid.height + 0.1;
  final texts = <PainterShape>[];
  for (final (y, line) in hints.rows.indexed) {
    var x = left;
    for (final hint in line.reversed) {
      final length = '$hint'.length * _digit;
      x -= length + _gap;
      texts.add(
        PainterText(
          x + _gap / 2 + length / 2,
          top + y + 0.5,
          '$hint',
          size: _size,
          color: boardGiven,
        ),
      );
    }
  }
  for (final (x, line) in hints.columns.indexed) {
    for (final (i, hint) in line.reversed.indexed) {
      texts.add(
        PainterText(
          left + x + 0.5,
          top - 0.6 - i,
          '$hint',
          size: _size,
          color: boardGiven,
        ),
      );
    }
  }
  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: boardPaper),
    ...texts,
    ...cellShapes(grid, left: left, top: top),
    ...gridLines(grid.width, grid.height, left: left, top: top, bold: true),
  ]);
}
