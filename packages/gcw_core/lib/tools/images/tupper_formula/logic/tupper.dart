/// Tuppers Formel, verallgemeinert auf beliebige Höhen und mehrere Farben.
///
/// Der Punkt (x, y) hat die Farbe ⌊⌊y/h⌋ · c^(−h·x − (y mod h))⌋ mod c. Gezeichnet
/// wird 0 ≤ x < Breite und k ≤ y < k + h, die Zeile mit y = k steht unten. Mit
/// h = 17 und c = 2 ist das Tuppers Formel.
library;

/// Farbnummern, Zeile für Zeile von oben links.
List<int> tupperImage(BigInt k, int width, int height, int colors) {
  final h = BigInt.from(height);
  final offset = (k % h).toInt();
  // Ziffern zur Basis c, die niederwertigste zuletzt.
  final digits = (k ~/ h).toRadixString(colors);
  final next = offset == 0 ? '' : (k ~/ h + BigInt.one).toRadixString(colors);
  int color(String digits, int place) => place < digits.length
      ? int.parse(digits[digits.length - 1 - place], radix: colors)
      : 0;
  return [
    for (var row = height - 1; row >= 0; row--)
      for (var x = 0; x < width; x++)
        offset + row < height
            ? color(digits, height * x + offset + row)
            : color(next, height * x + offset + row - height),
  ];
}

/// So viele Spalten hat das ganze Bild zu [k].
int tupperWidth(BigInt k, int height, int colors) {
  final q = k ~/ BigInt.from(height);
  return q == BigInt.zero
      ? 0
      : (q.toRadixString(colors).length / height).ceil();
}

/// Die Umkehrung von [tupperImage]: k zu einem Bild.
BigInt tupperNumber(List<int> cells, int width, int height, int colors) {
  final digits = StringBuffer();
  for (var x = width - 1; x >= 0; x--) {
    for (var y = 0; y < height; y++) {
      digits.write(cells[y * width + x].toRadixString(colors));
    }
  }
  return BigInt.parse('$digits', radix: colors) * BigInt.from(height);
}

/// Farben zu den Nummern. Die ersten 16 sind die der alten App.
const tupperColors = [
  0xFFFFFF, 0x000000, 0x00AAAA, 0xAA00AA, 0xFFEB3B, 0x00AA00, //
  0xFF9800, 0x0000FF, 0xAAAAAA, 0x555555, 0xAA0000, 0xFF0000,
  0xFFFF00, 0x0000AA, 0x00FF00, 0x00FFFF, 0x1B5E20, 0x006064,
  0x9C27B0, 0xFF5722, 0x795548, 0x3E2723, 0xFF80AB, 0x8BC34A,
];
