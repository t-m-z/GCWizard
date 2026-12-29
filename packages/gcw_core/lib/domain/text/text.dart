/// Buchstaben umformen (ARC-027).
///
/// Gemeinsame Logik vieler Tools, übernommen aus der alten App
/// (`utils/string_utils.dart`); gleiche Eingaben liefern gleiche Ergebnisse.
/// Hier steht nur, was ein migriertes Tool oder geteilte Logik schon braucht.
library;

import 'package:diacritic/diacritic.dart';

/// Ersetzt Umlaute und `æ`, `ß` durch zwei Buchstaben: `Ä` → `AE`, `ß` → `ss`.
String normalizeUmlauts(String input) => input.split('').map((letter) {
  if (letter == 'ß') return 'ss';
  if (letter == 'ẞ') return 'SS';
  final out = switch (letter.toLowerCase()) {
    'ä' || 'æ' => 'ae',
    'ö' => 'oe',
    'ü' => 'ue',
    _ => letter,
  };
  return letter == letter.toLowerCase() ? out : out.toUpperCase();
}).join();

/// Buchstaben mit Akzent ohne Akzent: `é` → `e`, `Ä` → `A`.
String stripDiacritics(String text) => removeDiacritics(text);

/// Wie [normalizeUmlauts], dazu Buchstaben mit Akzent ohne Akzent: `é` → `e`.
String removeAccents(String text) => removeDiacritics(normalizeUmlauts(text));

/// Fügt nach je [n] Zeichen [textToInsert] ein, nie am Ende.
String insertEveryNthCharacter(String input, int n, String textToInsert) {
  if (n <= 0) return input;
  final buffer = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    if (i > 0 && i % n == 0) buffer.write(textToInsert);
    buffer.write(input[i]);
  }
  return '$buffer';
}

/// Ist [letter] nicht leer und ganz in Großschreibung? Zeichen ohne
/// Kleinschreibung (Ziffern) gelten als groß, `ß` nicht.
bool isUpperCase(String letter) =>
    letter.isNotEmpty && letter != 'ß' && letter.toUpperCase() == letter;

/// Großschreibung, bei der `ß` zu `ẞ` wird statt zu `SS`. Die Länge bleibt.
String toUpperCaseWithSZ(String text) =>
    text.replaceAll('ß', 'ẞ').toUpperCase();
