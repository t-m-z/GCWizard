/// Verschieben in einem Alphabet: Caesar, ROT-5, ROT-13, ROT-18, ROT-47
/// (ARC-027).
///
/// Gemeinsame Logik vieler Tools, übernommen aus der alten App
/// (`crypto_and_encodings/rotation`); gleiche Eingaben liefern gleiche
/// Ergebnisse.
library;

import '../text/text.dart';

const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _digits = '0123456789';
const _ascii =
    '!"#\$%&\'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    '[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~';

/// Verschiebt jedes Zeichen aus [input] im [alphabet] um [key] Stellen; [key]
/// darf negativ oder größer als das Alphabet sein.
///
/// Mit [ignoreCase] zählt Groß- und Kleinschreibung nicht beim Suchen, bleibt
/// aber in der Ausgabe erhalten. Zeichen außerhalb des Alphabets bleiben stehen
/// oder entfallen mit [removeUnknownCharacters].
String rotateText(
  String input,
  int key, {
  String alphabet = _letters,
  bool removeUnknownCharacters = false,
  bool ignoreCase = true,
}) {
  final letters = ignoreCase ? toUpperCaseWithSZ(alphabet) : alphabet;
  return input.split('').map((char) {
    final index = letters.indexOf(ignoreCase ? toUpperCaseWithSZ(char) : char);
    if (index < 0) return removeUnknownCharacters ? '' : char;
    final rotated = letters[(index + key) % letters.length];
    return ignoreCase && !isUpperCase(char) ? rotated.toLowerCase() : rotated;
  }).join();
}

String rot5(String input) => rotateText(input, 5, alphabet: _digits);

String rot13(String input) => rotateText(input, 13);

/// ROT-13 für Buchstaben und ROT-5 für Ziffern.
String rot18(String input) => rot5(rot13(input));

String rot47(String input) =>
    rotateText(input, 47, alphabet: _ascii, ignoreCase: false);
