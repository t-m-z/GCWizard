/// Das Brett von Tridoku: ein Dreieck aus 81 Dreiecken (ARC-027).
///
/// Jede Ziffer steht genau einmal in jedem der neun großen Dreiecke, auf jeder
/// Seite des ganzen Dreiecks und auf jeder Seite des inneren. Dreiecke, die sich
/// auch nur an einer Ecke berühren, haben verschiedene Ziffern.
library;

import 'number_board.dart';

const _rows = 9;

/// Nummer des Dreiecks in Reihe [row], das [column]-te von links. Gerade zeigen
/// nach oben, ungerade nach unten.
int _cell(int row, int column) => row * row + column;

/// Ecken eines Dreiecks als (Reihe, Punkt in der Reihe).
final List<List<(int, int)>> triangleCorners = [
  for (var row = 0; row < _rows; row++)
    for (var column = 0; column <= 2 * row; column++)
      if (column.isEven)
        [(row, column ~/ 2), (row + 1, column ~/ 2), (row + 1, column ~/ 2 + 1)]
      else
        [
          (row, column ~/ 2),
          (row, column ~/ 2 + 1),
          (row + 1, column ~/ 2 + 1),
        ],
];

/// Die drei Seiten des ganzen Dreiecks.
final triangleSides = [
  [for (var row = 0; row < _rows; row++) _cell(row, 0)],
  [for (var row = 0; row < _rows; row++) _cell(row, 2 * row)],
  [for (var i = 0; i < _rows; i++) _cell(_rows - 1, 2 * i)],
];

/// Die drei Seiten des inneren Dreiecks, das auf der Spitze steht.
final innerTriangleSides = [
  [for (var i = 0; i < 9; i++) _cell(4, i)],
  [for (var i = 0; i < 9; i++) _cell(4 + (i + 1) ~/ 2, i)],
  [for (var i = 0; i < 9; i++) _cell(4 + (i + 1) ~/ 2, 8 + i % 2)],
];

final tridokuBoard = NumberBoard(
  [for (var row = 0; row < _rows; row++) 2 * row + 1],
  [
    ...triangleSides,
    ...innerTriangleSides,
    for (var row = 0; row < 3; row++)
      for (var column = 0; column <= 2 * row; column++) _block(row, column),
  ],
  alsoDifferent: [
    for (final (a, corners) in triangleCorners.indexed)
      for (var b = a + 1; b < triangleCorners.length; b++)
        if (corners.any(triangleCorners[b].contains)) (a, b),
  ],
);

/// Eines der neun großen Dreiecke.
List<int> _block(int row, int column) => [
  if (column.isEven)
    for (var i = 0; i < 3; i++)
      for (var k = 0; k <= 2 * i; k++) _cell(3 * row + i, 3 * column + k)
  else
    for (var i = 0; i < 3; i++)
      for (var k = 0; k < 5 - 2 * i; k++)
        _cell(3 * row + i, 3 * column - 2 + 2 * i + k),
];
