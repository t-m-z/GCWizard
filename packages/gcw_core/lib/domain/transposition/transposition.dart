/// Text zeilenweise in ein Gitter schreiben und spaltenweise lesen (ARC-027).
///
/// Übernommen aus der alten App (`_common/logic/transposition.dart`).
library;

import 'dart:math';

/// Größe des Gitters und Reihenfolge, in der seine Zellen gelesen werden.
({int length, List<int> order}) _grid(
  int length,
  int? rows,
  int? columns,
  int width,
) {
  final needed = (length / width).ceil();
  if (columns == null || columns < 1) {
    rows = max(1, rows ?? 1);
    columns = (needed / rows).ceil();
  }
  if (rows == null || rows < 1) rows = (needed / columns).ceil();
  final cells = min(needed, rows * columns);
  return (
    length: min(length, rows * columns * width),
    order: [
      for (var column = 0; column < columns; column++)
        for (var cell = column; cell < cells; cell += columns) cell,
    ],
  );
}

/// Schreibt [text] in Zellen zu je [width] Zeichen Zeile für Zeile und liest
/// Spalte für Spalte. Fehlt [rows] oder [columns] oder ist es 0, wird das Gitter
/// so groß wie nötig. Was nicht hineinpasst, entfällt.
String encryptTransposition(
  String text, {
  int? rows,
  int? columns,
  int width = 1,
}) {
  if (text.isEmpty) return '';
  width = max(1, width);
  final (:length, :order) = _grid(text.length, rows, columns, width);
  return [
    for (final cell in order)
      text.substring(cell * width, min(length, (cell + 1) * width)),
  ].join();
}

/// Umkehrung von [encryptTransposition].
String decryptTransposition(
  String text, {
  int? rows,
  int? columns,
  int width = 1,
}) {
  if (text.isEmpty) return '';
  width = max(1, width);
  final (:length, :order) = _grid(text.length, rows, columns, width);
  final cells = List.filled(order.length, '');
  var position = 0;
  for (final cell in order) {
    final end = position + min<int>(width, length - cell * width);
    cells[cell] = text.substring(position, end);
    position = end;
  }
  return cells.join();
}
