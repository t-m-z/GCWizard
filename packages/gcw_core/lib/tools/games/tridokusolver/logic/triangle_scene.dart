/// Zeichnung des Bretts von Tridoku.
library;

import 'dart:math';

import '../../../../domain/boards/triangle_board.dart';
import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/board_field.dart';

// Die Seiten des ganzen und des inneren Dreiecks, wie in der alten App farbig.
const _side = 0xFFCFD8DC, _inner = 0xFFBBDEFB, _both = 0xFFC8E6C9;

final _height = sqrt(3) / 2;
const _margin = 0.1;

(double, double) _at((int, int) corner) =>
    ((9 - corner.$1) / 2 + corner.$2 + _margin, corner.$1 * _height + _margin);

final _onSide = {for (final side in triangleSides) ...side},
    _onInner = {for (final side in innerTriangleSides) ...side};

int _paper(int cell) =>
    switch ((_onSide.contains(cell), _onInner.contains(cell))) {
      (true, true) => _both,
      (true, false) => _side,
      (false, true) => _inner,
      _ => boardPaper,
    };

PainterScene triangleScene(
  List<String?> values, {
  int? selected,
  int Function(int cell)? colorOf,
}) => PainterScene(9 + 2 * _margin, 9 * _height + 2 * _margin, [
  for (final (cell, corners) in triangleCorners.indexed)
    PainterPolygon(
      [for (final corner in corners) _at(corner)],
      id: _name(cell),
      color: cell == selected ? boardSelected : _paper(cell),
      tone: toneOf(cell == selected),
    ),
  for (final (cell, corners) in triangleCorners.indexed)
    if (values[cell] case final value?)
      PainterText(
        corners.map((c) => _at(c).$1).reduce((a, b) => a + b) / 3,
        corners.map((c) => _at(c).$2).reduce((a, b) => a + b) / 3,
        value,
        size: 0.5,
        color: colorOf?.call(cell) ?? boardGiven,
      ),
  for (var i = 0; i <= 9; i++)
    for (final (from, to) in [
      if (i > 0) ((i, 0), (i, i)),
      if (i < 9) ((i, 0), (9, 9 - i)),
      if (i < 9) ((i, i), (9, i)),
    ])
      PainterPolygon(
        strokeOutline(_at(from), _at(to), i % 3 == 0 ? 0.08 : 0.02),
        color: boardLine,
      ),
]);

String _name(int cell) {
  final row = sqrt(cell).floor();
  return 'r${row + 1}c${cell - row * row + 1}';
}
