/// Raster aus an- und ausgeschalteten Kästchen: Text, Zeichnung und Eingabe.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../src/board_input.dart';
import '../../../src/painter_scene.dart';
import 'board_field.dart';

/// Bis zu dieser Seitenlänge lässt sich ein Raster antippen.
const _maxTapped = 60;

/// Mehr Formen zeichnet kein Handy flüssig.
const _maxShapes = 40000;

final class CellGrid {
  final int width, height;

  /// Zeile für Zeile, 1 ist an.
  final Uint8List cells;

  CellGrid(this.width, this.height, [Uint8List? cells])
    : cells = cells ?? Uint8List(width * height);

  bool at(int x, int y) => cells[y * width + x] == 1;
  void set(int x, int y) => cells[y * width + x] = 1;

  int get count => cells.fold(0, (sum, cell) => sum + cell);

  /// Dasselbe, unten und rechts aufgefüllt oder abgeschnitten.
  CellGrid resized(int width, int height) {
    if (width == this.width && height == this.height) return this;
    final result = CellGrid(width, height);
    for (var y = 0; y < min(height, this.height); y++) {
      for (var x = 0; x < min(width, this.width); x++) {
        if (at(x, y)) result.set(x, y);
      }
    }
    return result;
  }

  /// Rechte untere Ecke des kleinsten Rechtecks um alles, was an ist.
  (int, int) get extent {
    var right = 0, bottom = 0;
    for (final (i, cell) in cells.indexed) {
      if (cell == 1) {
        right = max(right, i % width + 1);
        bottom = i ~/ width + 1;
      }
    }
    return (right, bottom);
  }

  String get text => [
    for (var y = 0; y < height; y++)
      [for (var x = 0; x < width; x++) at(x, y) ? '#' : '.'].join(),
  ].join('\n');
}

final _off = RegExp(r'[ .,_0-]');

/// Liest Zeilen aus `#` (an) und `.` (aus). Auch andere Zeichen gelten als an,
/// `0`, `-`, `_` und Leerzeichen als aus.
CellGrid readCells(String text) {
  final lines = text.trimRight().split(RegExp(r'\r?\n'));
  final grid = CellGrid(
    lines.map((line) => line.length).reduce(max),
    lines.length,
  );
  for (final (y, line) in lines.indexed) {
    for (var x = 0; x < line.length; x++) {
      if (!_off.hasMatch(line[x])) grid.set(x, y);
    }
  }
  return grid;
}

/// Formen für [grid] mit Kästchen der Größe 1 ab ([left], [top]). Nachbarn in
/// einer Zeile sind eine Form.
List<PainterShape> cellShapes(
  CellGrid grid, {
  double left = 0,
  double top = 0,
  int Function(int x, int y)? colorOf,
}) {
  final shapes = <PainterShape>[];
  for (var y = 0; y < grid.height; y++) {
    for (var x = 0; x < grid.width; x++) {
      if (!grid.at(x, y)) continue;
      final start = x;
      while (x + 1 < grid.width && grid.at(x + 1, y)) {
        x++;
      }
      shapes.add(
        PainterPolygon(
          rectOutline(left + start, top + y, x + 1.0 - start, 1),
          color: boardGiven,
        ),
      );
    }
  }
  return shapes;
}

/// Linien zwischen den Kästchen, jede fünfte dicker, wenn [bold].
List<PainterShape> gridLines(
  int width,
  int height, {
  double left = 0,
  double top = 0,
  bool bold = false,
}) => [
  for (var x = 0; x <= width; x++)
    if (bold && x % 5 == 0 ? 0.1 : 0.04 case final line)
      PainterPolygon(
        rectOutline(left + x - line / 2, top, line, height.toDouble()),
        color: _line,
      ),
  for (var y = 0; y <= height; y++)
    if (bold && y % 5 == 0 ? 0.1 : 0.04 case final line)
      PainterPolygon(
        rectOutline(left, top + y - line / 2, width.toDouble(), line),
        color: _line,
      ),
];

const _line = 0xFF90A4AE;

/// Die Zeichnung oder `null`, wenn sie zu viele Teile hätte.
PainterScene? cellScene(CellGrid grid) {
  final shapes = cellShapes(grid);
  if (shapes.length > _maxShapes) return null;
  final width = grid.width.toDouble(), height = grid.height.toDouble();
  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: boardPaper),
    ...shapes,
    if (max(grid.width, grid.height) <= _maxTapped)
      ...gridLines(grid.width, grid.height),
  ]);
}

/// Eingabe durch Antippen. [read] liest den Text in ein Raster der Größe, die
/// gezeichnet werden soll.
BoardInput cellInput(CellGrid Function(String text) read, String current) {
  final shown = read(current);
  final tapped = max(shown.width, shown.height) <= _maxTapped;
  final names = [
    if (tapped)
      for (var y = 0; y < shown.height; y++)
        for (var x = 0; x < shown.width; x++) 'r${y + 1}c${x + 1}',
  ];
  return BoardInput(
    cells: names,
    read: (text) => [
      if (tapped)
        for (final cell in read(text).cells) cell == 1 ? '#' : null,
    ],
    write: (values) => throw UnsupportedError('toggled'),
    toggled: (text, name) {
      final grid = read(text), cell = names.indexOf(name);
      if (cell < 0) return text;
      final cells = Uint8List.fromList(grid.cells);
      cells[cell] = 1 - cells[cell];
      final next = CellGrid(grid.width, grid.height, cells);
      return next.count == 0 ? '' : next.text;
    },
    scene: (_, {selected}) {
      final scene = cellScene(shown) ?? const PainterScene(1, 1, []);
      return PainterScene(scene.width, scene.height, [
        // Unter der Zeichnung liegen die Trefferzonen.
        if (tapped)
          for (final (i, name) in names.indexed)
            PainterPolygon(
              rectOutline(
                (i % shown.width).toDouble(),
                (i ~/ shown.width).toDouble(),
                1,
                1,
              ),
              id: name,
              tone: toneOf(shown.cells[i] == 1),
              color: boardPaper,
            ),
        ...scene.shapes.skip(tapped ? 1 : 0),
      ]);
    },
    helperKey: 'board.toggle_helper',
  );
}
