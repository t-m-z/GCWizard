/// Chiffrierscheibe: Buchstaben ↔ Zahlen 1 bis 26 (TOOL-006). Übernommen aus
/// der alten App; gleiche Eingaben liefern gleiche Ergebnisse.
///
/// [key] ist überall der Wert des Buchstabens A.
library;

const _codeA = 0x41;

/// Der Wert von A, wenn [letter] (`A` bis `Z`) den Wert [value] hat.
int cipherWheelKey(String letter, int value) =>
    (value - (letter.codeUnitAt(0) - _codeA) - 1) % 26 + 1;

/// Text → Zahlen. Alles außer A bis Z entfällt.
List<int> encodeCipherWheel(String input, int key) => [
  for (final code
      in input.toUpperCase().replaceAll(RegExp('[^A-Z]'), '').codeUnits)
    (code - _codeA + key - 1) % 26 + 1,
];

/// Zahlen → Text. Jede Zahl gilt modulo 26; was keine Ziffer ist, trennt.
String decodeCipherWheel(String input, int key) => String.fromCharCodes([
  for (final match in RegExp(r'\d+').allMatches(input))
    _codeA +
        ((BigInt.parse(match[0]!) - BigInt.from(key)) % BigInt.from(26))
            .toInt(),
]);
