/// Die Zeichnung zum Antippen.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/board_input.dart';
import '../../../../src/painter_scene.dart';
import 'tupper.dart';

/// Mehr Kästchen lassen sich nicht antippen, nur schreiben.
const _maxTapped = 4000;

const _line = 0xFF90A4AE, _selected = 0xFFFFAB40;

/// Kästchen Zeile für Zeile. `.`, `_` und Leerzeichen sind 0, `#` ist 1; was
/// übersteht oder keine Farbe ist, fällt weg.
List<int> readTupperCells(String text, int width, int height, int colors) {
  final lines = text.split(RegExp(r'\r?\n'));
  int color(int x, int y) {
    if (y >= lines.length || x >= lines[y].length) return 0;
    final char = lines[y][x];
    if (char == '#') return 1;
    final value = int.tryParse(char, radix: 36) ?? 0;
    return value < colors ? value : 0;
  }

  return [
    for (var y = 0; y < height; y++)
      for (var x = 0; x < width; x++) color(x, y),
  ];
}

BoardInput tupperBoard(
  String current, {
  required int width,
  required int height,
  required int colors,
}) {
  final tapped = width * height <= _maxTapped;
  final names = [
    if (tapped)
      for (var y = 0; y < height; y++)
        for (var x = 0; x < width; x++) 'r${y + 1}c${x + 1}',
  ];
  String write(List<int> cells) => [
    for (var y = 0; y < height; y++)
      [
        for (final cell in cells.skip(y * width).take(width))
          cell == 0
              ? '.'
              : colors == 2
              ? '#'
              : cell.toRadixString(36).toUpperCase(),
      ].join(),
  ].join('\n');

  return BoardInput(
    cells: names,
    keys: [for (var i = 1; i < colors; i++) i.toRadixString(36).toUpperCase()],
    read: (text) => [
      if (tapped)
        for (final cell in readTupperCells(text, width, height, colors))
          cell == 0 ? null : cell.toRadixString(36).toUpperCase(),
    ],
    write: (values) => write([
      for (final value in values)
        value == null ? 0 : int.parse(value, radix: 36),
    ]),
    toggled: colors > 2
        ? null
        : (text, name) {
            final cells = readTupperCells(text, width, height, colors),
                cell = names.indexOf(name);
            if (cell < 0) return text;
            cells[cell] = 1 - cells[cell];
            return cells.every((c) => c == 0) ? '' : write(cells);
          },
    scene: (_, {selected}) {
      final cells = readTupperCells(current, width, height, colors);
      final lines = max(width, height) <= 60;
      return PainterScene(width.toDouble(), height.toDouble(), [
        if (tapped)
          for (final (i, cell) in cells.indexed)
            PainterPolygon(
              rectOutline(
                (i % width).toDouble(),
                (i ~/ width).toDouble(),
                1,
                1,
              ),
              id: names[i],
              tone: toneOf(cell > 0),
              color: names[i] == selected
                  ? _selected
                  : 0xFF000000 | tupperColors[cell],
            )
        else
          PainterPolygon(
            rectOutline(0, 0, width.toDouble(), height.toDouble()),
            color: 0xFFFFFFFF,
          ),
        for (var x = 0; x <= width; x += lines ? 1 : width)
          PainterPolygon(
            rectOutline(x - 0.02, 0, 0.04, height.toDouble()),
            color: _line,
          ),
        for (var y = 0; y <= height; y += lines ? 1 : height)
          PainterPolygon(
            rectOutline(0, y - 0.02, width.toDouble(), 0.04),
            color: _line,
          ),
      ]);
    },
    helperKey: colors > 2
        ? 'tupper_formula.board_helper'
        : 'board.toggle_helper',
  );
}
