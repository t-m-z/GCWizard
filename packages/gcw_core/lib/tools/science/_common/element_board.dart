/// Tafel der Elemente zum Antippen. Der Wert des Feldes ist das Symbol.
library;

import '../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../src/board_input.dart';
import '../../../src/painter_scene.dart';

/// Ein Element an seinem Platz; [column] und [row] zählen ab 0.
typedef ElementCell = ({
  String symbol,
  int number,
  int column,
  double row,
  int color,

  /// Zweite Farbe in der unteren rechten Hälfte.
  int? secondColor,
  int textColor,
});

/// Beschriftung am Rand.
typedef ElementLabel = ({String text, double x, double y});

const elementText = 0xFF101820;

const _paper = 0xFFFFFFFF, _line = 0xFF455A64, _selected = 0xFFFFC107;

/// Ein Kästchen ist etwas höher als breit, damit Zahl und Symbol passen.
const elementHeight = 1.4;

/// Das Element zu Symbol oder Ordnungszahl.
ElementCell? elementNamed(List<ElementCell> cells, String text) {
  final name = text.trim().toLowerCase(), number = int.tryParse(name);
  return cells
      .where((e) => e.symbol.toLowerCase() == name || e.number == number)
      .firstOrNull;
}

BoardInput elementBoard(
  List<ElementCell> cells,
  List<ElementLabel> labels, {
  required double width,
  required double rows,
  required String current,
  required String helperKey,
}) {
  final chosen = elementNamed(cells, current)?.symbol;
  return BoardInput(
    cells: [for (final cell in cells) cell.symbol],
    read: (text) => [for (final cell in cells) cell.symbol],
    write: (values) => throw UnsupportedError('toggled'),
    toggled: (text, cell) => cell,
    helperKey: helperKey,
    wide: true,
    scene: (_, {selected}) => PainterScene(width, rows * elementHeight, [
      PainterPolygon(
        rectOutline(0, 0, width, rows * elementHeight),
        color: _paper,
      ),
      for (final (:text, :x, :y) in labels)
        PainterText(x, y, text, size: 0.42, color: elementText),
      for (final cell in cells) ..._shapes(cell, cell.symbol == chosen),
    ]),
  );
}

List<PainterShape> _shapes(ElementCell cell, bool chosen) {
  const gap = 0.03;
  final x = cell.column.toDouble(), y = cell.row * elementHeight;
  final left = x + gap, top = y + gap;
  final right = x + 1 - gap, bottom = y + elementHeight - gap;
  return [
    PainterPolygon(
      rectOutline(x, y, 1, elementHeight),
      id: cell.symbol,
      tone: toneOf(chosen),
      color: _line,
    ),
    PainterPolygon(
      rectOutline(left, top, right - left, bottom - top),
      color: chosen ? _selected : cell.color,
    ),
    if (cell.secondColor case final color? when !chosen)
      PainterPolygon([
        (right, top),
        (right, bottom),
        (left, bottom),
      ], color: color),
    PainterText(
      x + 0.5,
      y + 0.36,
      '${cell.number}',
      size: 0.42,
      color: elementText,
    ),
    PainterText(
      x + 0.5,
      y + 0.92,
      cell.symbol,
      size: 0.7,
      color: cell.textColor,
    ),
  ];
}
