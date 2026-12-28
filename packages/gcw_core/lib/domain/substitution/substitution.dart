/// Zeichenfolgen ersetzen (ARC-027).
///
/// Gemeinsame Logik vieler Tools, übernommen aus der alten App
/// (`crypto_and_encodings/substitution`); gleiche Eingaben liefern gleiche
/// Ergebnisse.
library;

import 'dart:collection';

/// Ersetzt in [input] jeden Schlüssel aus [substitutions] durch seinen Wert.
///
/// Längere Schlüssel gehen vor. Ersetztes wird nie noch einmal ersetzt. Ohne
/// [caseSensitive] wird alles in Großschreibung verglichen und ausgegeben.
String substitution(
  String input,
  Map<String, String> substitutions, {
  bool caseSensitive = true,
}) {
  if (input.isEmpty) return '';
  if (!caseSensitive) input = input.toUpperCase();

  final replacements = <String, String>{};
  for (final MapEntry(:key, :value) in substitutions.entries) {
    if (key.isEmpty) continue;
    if (caseSensitive) {
      replacements.putIfAbsent(key, () => value);
    } else {
      replacements.putIfAbsent(key.toUpperCase(), () => value.toUpperCase());
    }
  }
  if (replacements.isEmpty) return input;

  final keys = replacements.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  // Stelle in [input] → was dort steht. Gefundenes wird im Text durch Nullen
  // ersetzt: Die Stellen bleiben gleich, und kein Zeichen zählt doppelt.
  final found = SplayTreeMap<int, String>();
  for (final key in keys) {
    var index = input.indexOf(key);
    while (index >= 0) {
      final at = index;
      found.putIfAbsent(at, () => key);
      input = input.replaceRange(at, at + key.length, '\u0000' * key.length);
      index = input.indexOf(key, at + key.length);
    }
  }
  for (var i = 0; i < input.length; i++) {
    if (input[i] != '\u0000') found.putIfAbsent(i, () => input[i]);
  }
  return found.values.map((part) => replacements[part] ?? part).join();
}
