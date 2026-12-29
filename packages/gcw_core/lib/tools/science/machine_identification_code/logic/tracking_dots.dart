/// Das Raster aus 15 Spalten und 8 Zeilen, das Xerox DocuColor auf jede Seite
/// druckt.
///
/// Ein Punkt heißt nach Spalte (`01` bis `15`) und Zeile (`0` bis `7`). Zeile 0
/// ergänzt jede Spalte, Spalte 1 jede Zeile auf eine ungerade Zahl von Punkten.
/// In den Zeilen 1 bis 7 steht eine Zahl, oben das höchste Bit.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

const _columns = 15, _rows = 8;

/// Bedeutung der Spalten (Textschlüssel).
const dotColumns = [
  'machine_identification_code.row_parity',
  'machine_identification_code.minute',
  'machine_identification_code.unused',
  'machine_identification_code.unused',
  'machine_identification_code.hour',
  'machine_identification_code.day',
  'machine_identification_code.month',
  'machine_identification_code.year',
  'machine_identification_code.unused',
  'machine_identification_code.separator',
  'machine_identification_code.serial_part',
  'machine_identification_code.serial_part',
  'machine_identification_code.serial_part',
  'machine_identification_code.serial_part',
  'machine_identification_code.unknown',
];

String _dot(int column, int row) => '${'$column'.padLeft(2, '0')}$row';

/// Die Spalte als acht Bit, Zeile 0 zuerst.
String columnBits(Set<String> dots, int column) => [
  for (var row = 0; row < _rows; row++)
    dots.contains(_dot(column, row)) ? '1' : '0',
].join();

/// Die Zahl einer Spalte. Nur bei Spalte 1 zählt Zeile 0 mit.
int columnValue(Set<String> dots, int column) => int.parse(
  columnBits(dots, column).substring(column == 1 ? 0 : 1),
  radix: 2,
);

/// Spalten und Zeilen, deren Punkte keine ungerade Zahl ergeben.
({List<int> columns, List<int> rows}) parityErrors(Set<String> dots) => (
  columns: [
    for (var column = 2; column <= _columns; column++)
      if ([
        for (var row = 0; row < _rows; row++)
          if (dots.contains(_dot(column, row))) row,
      ].length.isEven)
        column,
  ],
  rows: [
    for (var row = 1; row < _rows; row++)
      if ([
        for (var column = 1; column <= _columns; column++)
          if (dots.contains(_dot(column, row))) column,
      ].length.isEven)
        row,
  ],
);

/// Datum und Uhrzeit als `2015-03-01 11:40`.
String dotsTime(Set<String> dots) {
  String two(int column) => '${columnValue(dots, column)}'.padLeft(2, '0');
  return '${2000 + columnValue(dots, 8)}-${two(7)}-${two(6)} '
      '${two(5)}:${two(2)}';
}

/// Seriennummer: je Spalte zwei Ziffern, die vordersten in Spalte 14.
String dotsSerial(Set<String> dots) => [
  for (var column = 14; column > 10; column--)
    '${columnValue(dots, column)}'.padLeft(2, '0'),
].join();

final dotsInput = DisplayInput(
  segments: [
    for (var column = 1; column <= _columns; column++)
      for (var row = 0; row < _rows; row++) _dot(column, row),
  ],
  scene: _scene,
  side: 420,
);

/// Punkte im Raster, dazu die Nummern der Spalten und Zeilen. Angetippt wird
/// das ganze Kästchen.
PainterScene _scene(Set<String> lit) => PainterScene(_columns + 1, _rows + 1, [
  for (var column = 1; column <= _columns; column++)
    PainterText(column + 0.5, 0.5, '$column', size: 0.55, color: mastColor),
  for (var row = 0; row < _rows; row++)
    PainterText(0.5, row + 1.5, '$row', size: 0.55, color: mastColor),
  // Trennt die Prüfpunkte von den Daten.
  PainterPolygon(rectOutline(2, 1.98, _columns - 1, 0.04), color: mastColor),
  PainterPolygon(rectOutline(1.98, 2, 0.04, _rows - 1), color: mastColor),
  for (var column = 1; column <= _columns; column++)
    for (var row = 0; row < _rows; row++) ...[
      PainterCircle(
        column + 0.5,
        row + 1.5,
        0.36,
        tone: toneOf(lit.contains(_dot(column, row))),
      ),
      PainterPolygon(
        rectOutline(column.toDouble(), row + 1, 1, 1),
        id: _dot(column, row),
        color: invisible,
      ),
    ],
]);
