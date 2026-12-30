/// Zeichnung des Gitters und Eingabe durch Antippen.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/board_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/board_field.dart';
import 'grid_layout.dart';
import 'grid_marks.dart';

const _colors = {
  'R': 0xFFF44336,
  'Y': 0xFFFFEB3B,
  'B': 0xFF3F51B5,
  'G': 0xFF4CAF50,
  'K': 0xFF000000,
  'W': 0xFFFFFFFF,
};

/// Auf diesen Farben ist die Beschriftung weiß.
const _dark = {'B', 'K'};

const _line = 0xFF607D8B;

/// Dieselbe Farbe auf weißem Papier, blasser.
int _pale(int color) {
  int part(int shift) => 255 - (255 - (color >> shift & 0xFF)) * 2 ~/ 5;
  return 0xFF000000 | part(16) << 16 | part(8) << 8 | part(0);
}

/// Kästchen haben die Größe 1; die Köpfe nehmen links und oben genauso viel ein.
PainterScene gridScene(
  GridLayout layout,
  List<GridMark> marks, {
  required bool lines,
  bool tappable = false,
}) {
  final GridLayout(:boxes, :columns, :rows) = layout;
  final width = columns + 1.05, height = rows + 1.05;
  final shown = [
    for (final mark in marks)
      if (mark.column >= 1 &&
          mark.column <= columns &&
          mark.row >= 1 &&
          mark.row <= rows)
        mark,
  ];
  // Die letzte Farbe gilt.
  final colorAt = {
    for (final mark in shown) (mark.column, mark.row): mark.color,
  };
  final thin = max(columns, rows) > 20 ? 0.03 : 0.04;
  PainterText text(double x, double y, String text, [int color = boardGiven]) =>
      PainterText(
        x,
        y,
        text,
        size: min(0.62, 1.45 / text.runes.length),
        color: color,
      );
  PainterShape zone(String id, int x, int y) => PainterPolygon(
    rectOutline(x.toDouble(), y.toDouble(), 1, 1),
    id: id,
    color: invisible,
  );
  final strokes = <PainterShape>[
    if (lines)
      for (final (i, mark) in shown.indexed)
        if (i > 0 &&
            !shown[i - 1].endsLine &&
            (shown[i - 1].column, shown[i - 1].row) != (mark.column, mark.row))
          PainterPolygon(
            strokeOutline(
              (shown[i - 1].column + 0.5, shown[i - 1].row + 0.5),
              (mark.column + 0.5, mark.row + 0.5),
              0.14,
            ),
            color: _colors[mark.color],
          ),
  ];
  // Weiß fällt auf dem Papier nur mit Rand auf.
  List<PainterShape> dot((int, int) cell, String color, double radius) => [
    PainterCircle(cell.$1 + 0.5, cell.$2 + 0.5, radius + 0.03, color: _line),
    PainterCircle(cell.$1 + 0.5, cell.$2 + 0.5, radius, color: _colors[color]),
  ];
  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: boardPaper),
    if (boxes) ...[
      for (final MapEntry(key: (column, row), value: color) in colorAt.entries)
        PainterPolygon(
          rectOutline(column.toDouble(), row.toDouble(), 1, 1),
          color: lines ? _pale(_colors[color]!) : _colors[color],
        ),
      ..._rules(1, 1, columns + 1, rows + 1, thin, columns + 1, rows + 1),
    ] else
      ..._rules(1.5, 1.5, columns, rows, thin, columns + 0.8, rows + 0.8),
    for (final (i, label) in layout.columnLabels.indexed)
      text(i + 1.5, 0.5, label),
    for (final (i, label) in layout.rowLabels.indexed)
      text(0.5, i + 1.5, label),
    if (!boxes) ...[
      ...strokes,
      for (final MapEntry(key: cell, value: color) in colorAt.entries)
        ...dot(cell, color, lines ? 0.15 : 0.3),
    ] else ...[
      for (final (i, label) in layout.boxLabels.indexed)
        if (label != null)
          if ((i % columns + 1, i ~/ columns + 1) case final cell)
            text(
              cell.$1 + 0.5,
              cell.$2 + 0.5,
              label,
              !lines && _dark.contains(colorAt[cell]) ? boardPaper : boardGiven,
            ),
      ...strokes,
      if (lines)
        for (final (i, mark) in shown.indexed)
          if (i == 0 || shown[i - 1].endsLine)
            ...dot((mark.column, mark.row), mark.color, 0.12),
    ],
    if (tappable) ...[
      zone('all', 0, 0),
      for (var x = 1; x <= columns; x++) zone('c$x', x, 0),
      for (var y = 1; y <= rows; y++) ...[
        zone('r$y', 0, y),
        for (var x = 1; x <= columns; x++) zone('c${x}r$y', x, y),
      ],
    ],
  ]);
}

/// Waagerechte und senkrechte Linien im Abstand 1.
List<PainterShape> _rules(
  double left,
  double top,
  int columns,
  int rows,
  double thickness,
  double right,
  double bottom,
) => [
  for (var i = 0; i < columns; i++)
    PainterPolygon(
      rectOutline(
        left + i - thickness / 2,
        top == 1 ? 1 : 1.2,
        thickness,
        bottom - (top == 1 ? 1 : 1.2),
      ),
      color: _line,
    ),
  for (var i = 0; i < rows; i++)
    PainterPolygon(
      rectOutline(
        left == 1 ? 1 : 1.2,
        top + i - thickness / 2,
        right - (left == 1 ? 1 : 1.2),
        thickness,
      ),
      color: _line,
    ),
];

/// [color] ist die Wahl im Formular; der Radierer hat keinen Buchstaben.
BoardInput gridInput(
  GridLayout layout,
  String text, {
  required bool lines,
  required String? color,
}) => BoardInput(
  cells: const [],
  read: (_) => const [],
  write: (_) => throw UnsupportedError('toggled'),
  toggled: (text, name) {
    final column = RegExp(r'c(\d+)').firstMatch(name)?[1];
    final row = RegExp(r'r(\d+)').firstMatch(name)?[1];
    return writeMarks(
      tapped(
        readMarks(text).marks,
        [
          for (var y = 1; y <= layout.rows; y++)
            for (var x = 1; x <= layout.columns; x++)
              if ((column == null || '$x' == column) &&
                  (row == null || '$y' == row))
                (column: x, row: y),
        ],
        color,
        lines: lines,
      ),
    );
  },
  scene: (_, {selected}) =>
      gridScene(layout, readMarks(text).marks, lines: lines, tappable: true),
  helperKey: lines ? 'grid.helper_lines' : 'grid.helper_points',
  wide: true,
);
