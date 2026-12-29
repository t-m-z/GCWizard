/// Ein Muster, das eine Schrift aus Gleitern druckt: Jede Zeile der Schrift ist
/// ein Kreis von Gleitern, die immer wieder an derselben Stelle austreten.
library;

import '../../_common/cell_grid.dart';
import 'printer_data.dart';
import 'rle.dart';

/// Abstand zweier Zeilen und Weg eines Gleiters von Punkt zu Punkt.
const _lineX = 115, _lineY = 18, _turn = 23;

/// Punkte der Schrift: je Zeile die Spalten, die gefüllt sind.
({List<Set<int>> rows, int width}) _draw(String text) {
  final rows = [for (var i = 0; i < 10; i++) <int>{}];
  var left = 0, end = 0;
  for (final unit in text.codeUnits) {
    final glyph = printerFont[unit - 32];
    var width = 0;
    for (final (row, columns) in rows.indexed) {
      final bits = int.parse(glyph.substring(row * 4, row * 4 + 4), radix: 16);
      for (var column = 0; column < 16; column++) {
        if (bits & (0x8000 >> column) == 0) continue;
        columns.add(left + column);
        if (column > width) width = column;
      }
    }
    end = left + 16;
    left += width + 2;
  }
  return (rows: rows, width: end);
}

/// Zeichen in [text], die der Schrift fehlen.
Set<String> missingSigns(String text) => {
  for (final rune in text.runes)
    if (rune < 32 || rune - 32 >= printerFont.length - 1)
      String.fromCharCode(rune),
};

/// Das Muster zu [text] oder `null`, wenn es breiter als [maxLifeSize] würde.
CellGrid? printerPattern(String text) {
  final drawing = _draw(text);
  final turns = ((drawing.width + 10 - 5) / 4).ceil();
  final width = turns * 4 + 5;
  final source = readPattern(printerTemplate)!.grid;

  final cells = <(int, int)>{};
  void copy(
    int fromX,
    int fromY,
    int width,
    int height,
    int toX,
    int toY, {
    bool Function(int x, int y)? without,
  }) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (fromX + x >= source.width || fromY + y >= source.height) continue;
        if (source.at(fromX + x, fromY + y) &&
            !(without?.call(x, y) ?? false)) {
          cells.add((toX + x, toY + y));
        }
      }
    }
  }

  final topX = 18 + _turn * turns, bottomY = _turn * turns;
  copy(225, 0, 40, 45, topX, 2);
  copy(
    0,
    205,
    90,
    88,
    0,
    bottomY,
    without: (x, y) => x >= 31 && x < 82 && y < 35,
  );
  for (var n = 0; n < turns; n++) {
    copy(204, 29, 28, 39, topX - 21 - _turn * n, 31 + _turn * n);
  }

  // Stellen, an denen ein Gleiter für je einen Punkt steht.
  final (lastX, lastY) = (topX + 16, 44);
  final places = [
    (topX + 2, 20),
    (topX + 15, 20),
    (topX + 26, 32),
    (lastX, lastY),
    for (var n = 0; n < turns; n++) ...[
      (lastX - 12 - n * _turn, lastY + 11 + n * _turn),
      (lastX - (n + 1) * _turn, lastY + (n + 1) * _turn),
    ],
    (24, bottomY + 34),
    for (var n = turns - 1; n >= 0; n--) ...[
      (topX + 2 - (n + 1) * _turn, 20 + (n + 1) * _turn),
      (topX + 2 - 12 - n * _turn, 20 + 11 + n * _turn),
    ],
  ];

  final result = <(int, int)>{};
  for (final (row, dots) in drawing.rows.indexed) {
    final line = {
      for (final (x, y) in cells) (x + _lineX * row, y + _lineY * row),
    };
    for (var column = 0; column < width; column++) {
      if (dots.contains(column)) continue;
      final (x, y) =
          places[(places.length - 1 - row * 5 + column) % places.length];
      line.removeAll([
        for (var i = 0; i < 9; i++)
          (x + _lineX * row + i % 3, y + _lineY * row + i ~/ 3),
      ]);
    }
    result.addAll(line);
  }
  var right = 0, bottom = 0;
  for (final (x, y) in result) {
    if (x >= right) right = x + 1;
    if (y >= bottom) bottom = y + 1;
  }
  if (right > maxLifeSize || bottom > maxLifeSize) return null;
  final grid = CellGrid(right, bottom);
  for (final (x, y) in result) {
    grid.set(x, y);
  }
  return grid;
}
