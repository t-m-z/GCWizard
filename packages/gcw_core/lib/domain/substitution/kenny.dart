/// Kennys Code: drei Zeichen je Buchstabe, gezählt zur Basis 3.
library;

import '../text/text.dart';
import '../vigenere/vigenere.dart';

/// Je drei der drei Schlüssel sind ein Buchstabe, alles andere bleibt stehen.
String decodeKenny(
  String input,
  List<String> keys, {
  required bool caseSensitive,
}) {
  final byLength = [0, 1, 2]..sort((a, b) => keys[b].length - keys[a].length);
  // Ein Schlüssel an der Stelle [at], ohne Rücksicht auf die Schreibung.
  int? keyAt(int at) => byLength
      .where(
        (i) =>
            at + keys[i].length <= input.length &&
            input.substring(at, at + keys[i].length).toLowerCase() ==
                keys[i].toLowerCase(),
      )
      .firstOrNull;

  final out = StringBuffer();
  var i = 0;
  while (i < input.length) {
    var end = i;
    var value = 0;
    var count = 0;
    while (count < 3) {
      final key = keyAt(end);
      if (key == null) break;
      value = value * 3 + key;
      end += keys[key].length;
      count++;
    }
    if (count == 3 && value < 26) {
      final letter = latinLetters[value];
      out.write(
        caseSensitive && !isUpperCase(input[i]) ? letter.toLowerCase() : letter,
      );
      i = end;
    } else {
      // Kein Buchstabe: unverändert lassen.
      final length = count == 3 ? end - i : 1;
      final rest = input.substring(i, i + length);
      out.write(caseSensitive || rest == 'ß' ? rest : rest.toUpperCase());
      i += length;
    }
  }
  return '$out';
}
