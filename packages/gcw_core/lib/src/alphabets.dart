/// Erweiterungspunkt „Alphabete“ (EXT-040, ADR-0042).
///
/// Viele Geocaching-Tools rechnen mit Buchstabenwerten (A = 1, B = 2 …), aber
/// nicht jedes Alphabet ist A–Z: Deutsch kennt Ä, Ö, Ü, ß, andere Sprachen
/// andere Zeichen. Im Bestand nutzen sieben Dateien `alphabet_values`. Im
/// Neubau ist ein Alphabet ein **Datensatz** in `contrib/alphabets.dart`; der
/// Generator sammelt alle in `alphabets`, jedes Tool wählt eines über ein Feld
/// `AlphabetFieldKind`.
///
/// Eigene Alphabete der Nutzer sind Nutzerdaten (STATE-029) und gehören in
/// den Speicher, nicht in den Code – sie ergänzen die Liste zur Laufzeit.
library;

/// Ein Alphabet: Zeichen → Wert. Groß/Klein wird über [caseSensitive] gesteuert.
final class AlphabetInfo {
  final String key;
  final String labelKey;
  final Map<String, int> values;
  final bool caseSensitive;
  const AlphabetInfo(
    this.key,
    this.labelKey,
    this.values, {
    this.caseSensitive = false,
  });

  /// Wert eines Zeichens oder `null`, wenn es nicht im Alphabet steht.
  /// Erst das Zeichen selbst, dann (ohne [caseSensitive]) die Großform.
  /// Grund: `'ß'.toUpperCase()` ist `'SS'` – das stünde nie im Alphabet.
  int? valueOf(String char) =>
      values[char] ?? (caseSensitive ? null : values[char.toUpperCase()]);
}
