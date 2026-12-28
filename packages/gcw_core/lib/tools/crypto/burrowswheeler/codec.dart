/// Burrows-Wheeler-Transformation (TOOL-006). Übernommen aus der alten App;
/// gleiche Eingaben liefern gleiche Ergebnisse.
library;

/// Die letzten Zeichen aller sortierten Rotationen von [plain] und die Nummer
/// der Zeile (ab 1), in der [plain] selbst steht.
({String text, int index}) burrowsWheelerTransform(String plain) {
  final length = plain.length;
  int compare(int a, int b) {
    for (var i = 0; i < length; i++) {
      final order =
          plain.codeUnitAt((a + i) % length) -
          plain.codeUnitAt((b + i) % length);
      if (order != 0) return order;
    }
    return a - b;
  }

  // Jede Rotation ist durch die Stelle bestimmt, an der sie beginnt.
  final starts = List.generate(length, (i) => i)..sort(compare);
  // Bei Wiederholungen (`ABAB`) sind mehrere Zeilen gleich; es zählt die letzte.
  final index = starts.lastIndexWhere(
    (start) => plain.substring(start) + plain.substring(0, start) == plain,
  );
  return (
    text: [for (final start in starts) plain[(start + length - 1) % length]]
        .join(),
    index: index + 1,
  );
}

/// Kehrt [burrowsWheelerTransform] um. [index] liegt zwischen 1 und der Länge.
String burrowsWheelerInverse(String text, int index) {
  // Die sortierten Zeichen sind die erste Spalte der Tabelle. Gleiche Zeichen
  // behalten ihre Reihenfolge.
  final order = List.generate(text.length, (i) => i)
    ..sort((a, b) {
      final byChar = text.codeUnitAt(a) - text.codeUnitAt(b);
      return byChar != 0 ? byChar : a - b;
    });
  final plain = StringBuffer();
  var row = index - 1;
  for (var i = 0; i < text.length; i++) {
    row = order[row];
    plain.write(text[row]);
  }
  return '$plain';
}
