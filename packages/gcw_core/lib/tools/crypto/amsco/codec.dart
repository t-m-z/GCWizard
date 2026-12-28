/// AMSCO-Chiffre: Spaltentausch (TOOL-006). Übernommen aus der alten App;
/// gleiche Eingaben liefern gleiche Ergebnisse.
library;

import 'dart:math';

import '../../../src/result.dart';
import 'model.dart';

/// Text und das Gitter, aus dem er entsteht.
typedef AmscoResult = ({String text, String grid});

/// Spaltennummer → Felder von oben nach unten, in der Reihenfolge des
/// Schlüssels.
typedef _Grid = Map<int, List<String>>;

Result<AmscoResult> encodeAmsco(AmscoModel model) => _run(model, (input, key) {
  final grid = _createGrid(input, key, model.oneCharStart);
  final text = [
    for (var column = 1; column <= key.length; column++) ...grid[column]!,
  ].join();
  return (text, grid);
});

Result<AmscoResult> decodeAmsco(AmscoModel model) => _run(model, (input, key) {
  // Das Gitter gibt nur die Längen der Felder vor; gefüllt wird es danach
  // Spalte für Spalte.
  final grid = _createGrid(input, key, model.oneCharStart);
  var i = 0;
  for (var column = 1; column <= key.length; column++) {
    final cells = grid[column]!;
    for (var row = 0; row < cells.length; row++) {
      final end = i + cells[row].length;
      cells[row] = input.substring(i, end);
      i = end;
    }
  }
  return (_rows(grid).expand((row) => row).join(), grid);
});

Result<AmscoResult> _run(
  AmscoModel model,
  (String, _Grid) Function(String input, List<int> key) translate,
) {
  if (model.input.isEmpty) return const Ok((text: '', grid: ''));
  final key = _parseKey(model.key);
  if (key == null) {
    return const Err(AppException('error_amsco_key', fields: {'field': 'key'}));
  }
  final input = model.input.replaceAll(' ', '').toUpperCase();
  final (text, grid) = translate(input, key);
  return Ok((text: text, grid: _gridToString(grid)));
}

/// Die Ziffern 1 bis n, jede genau einmal, höchstens neun; sonst `null`.
List<int>? _parseKey(String key) {
  final digits = key.replaceAll(' ', '').split('');
  final columns = [for (final digit in digits) ?int.tryParse(digit)];
  if (columns.isEmpty || columns.length != digits.length) return null;
  for (var i = 1; i <= columns.length; i++) {
    if (!columns.contains(i)) return null;
  }
  return columns;
}

/// Verteilt [input] zeilenweise, abwechselnd ein und zwei Zeichen.
_Grid _createGrid(String input, List<int> key, bool oneCharStart) {
  final grid = <int, List<String>>{for (final column in key) column: []};
  var i = 0;
  for (var row = 0; i < input.length; row++) {
    for (var column = 0; column < key.length && i < input.length; column++) {
      // Bei gerader Spaltenzahl beginnt jede Zeile gleich.
      final alternate = key.length.isOdd ? column + row : column;
      final two = alternate.isOdd == oneCharStart;
      final end = min(i + (two ? 2 : 1), input.length);
      grid[key[column]]!.add(input.substring(i, end));
      i = end;
    }
  }
  return grid;
}

/// Die Zeilen des Gitters; die letzte kann kürzer sein.
Iterable<List<String>> _rows(_Grid grid) sync* {
  final height = grid.values.first.length;
  for (var row = 0; row < height; row++) {
    yield [
      for (final cells in grid.values)
        if (row < cells.length) cells[row],
    ];
  }
}

String _gridToString(_Grid grid) =>
    [grid.keys.map((column) => '$column'), ..._rows(grid)]
        .map((row) => row.map((cell) => cell.padRight(2)).join(' ').trimRight())
        .join('\n');
