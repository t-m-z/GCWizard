/// Fox-Code: Buchstabe ↔ Zeile und Spalte (TOOL-006). Übernommen aus der alten
/// App; gleiche Eingaben liefern gleiche Ergebnisse.
library;

/// Drei Zeilen zu je neun Zeichen; das letzte ist das Leerzeichen.
const _grid = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ ';
const _columns = 9;

/// Text → Zahlen von 11 bis 39. Andere Zeichen entfallen.
String encodeFox(String input) => [
  for (final char in input.toUpperCase().split(''))
    if (_grid.indexOf(char) case final index when index >= 0)
      '${index ~/ _columns + 1}${index % _columns + 1}',
].join(' ');

/// Zahlen → Text. Es zählen nur die Ziffern 1 bis 9, immer zwei zusammen;
/// unbekannte Paare und eine einzelne Ziffer am Ende entfallen.
String decodeFox(String input) {
  final digits = input.replaceAll(RegExp('[^1-9]'), '');
  final text = StringBuffer();
  for (var i = 0; i + 1 < digits.length; i += 2) {
    final row = int.parse(digits[i]) - 1;
    final column = int.parse(digits[i + 1]) - 1;
    if (row < 3) text.write(_grid[row * _columns + column]);
  }
  return '$text';
}
