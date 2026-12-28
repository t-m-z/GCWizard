/// Beghilos: Wort ↔ Ziffern (TOOL-006). Übernommen aus der alten App; gleiche
/// Eingaben liefern gleiche Ergebnisse.
library;

const _digits = {
  'b': '8',
  'e': '3',
  'H': '4',
  'i': '1',
  'l': '7',
  'o': '0',
  's': '5',
  'z': '2',
  'B': '8',
  'E': '3',
  'G': '9',
  'g': '6',
  'h': '4',
  'I': '1',
  'L': '7',
  'O': '0',
  'S': '5',
  'Z': '2',
  ' ': ' ',
  '.': '.',
};

const _swapped = {'6': '9', '9': '6'};

Map<String, String> _table({required bool nineToSix}) => {
  ..._digits,
  if (nineToSix) ..._swapped,
};

/// Wort → Ziffern.
String encodeBeghilos(String input, {required bool nineToSix}) =>
    _translate(input, _table(nineToSix: nineToSix));

/// Ziffern → Wort. Haben mehrere Buchstaben dieselbe Ziffer, gilt der letzte
/// Eintrag der Tabelle; darum entstehen Großbuchstaben, nur 4 wird zu `h`.
String decodeBeghilos(String input, {required bool nineToSix}) =>
    _translate(input, {
      for (final MapEntry(:key, :value) in _table(nineToSix: nineToSix).entries)
        value: key,
    });

/// Unbekannte Zeichen entfallen. Auf dem Kopf liest man von hinten.
String _translate(String input, Map<String, String> table) {
  final output = [for (final c in input.split('')) ?table[c]].join().trim();
  return output.split('').reversed.join();
}
