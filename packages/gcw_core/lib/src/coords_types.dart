/// Datentypen der Koordinatenformate (EXT-022).
///
/// Warum getrennt von `coords.dart`? Die Beitragsdateien importieren nur diese
/// Typen. Läge `coordinateFormats` in derselben Datei, entstünde ein Import-
/// Zyklus (coords → generiert → Beitrag → coords). So bleibt die Richtung klar.
library;

/// Wie ein Text erkannt wird: vollständig oder als Präfix (TL-114).
enum CoordinateParseMode { whole, prefix }

/// Ein Teilfeld eines Formats (EXT-022): Art und Label kommen aus Daten.
final class CoordinatePart {
  final String id;
  final String labelKey;
  final bool numeric;
  const CoordinatePart(this.id, this.labelKey, {this.numeric = false});
}

/// Ein Format: Schlüssel, Titel, Teilfelder, Untertypen und Operationen.
final class CoordinateFormatInfo {
  final String key;
  final String titleKey;

  /// Teilfelder; leer = freie Texteingabe (z. B. Dezimal).
  final List<CoordinatePart> parts;

  /// Erlaubte Untertypen (z. B. GK1–GK5); leer = keine.
  final List<String> subtypes;

  /// Wie der Text erkannt wird (ganze Eingabe oder Präfix).
  final CoordinateParseMode parseMode;

  /// `null` = Text passt nicht zu diesem Format.
  final (double, double)? Function(String input) parse;

  /// Kanonische Ausgabe (hier immer Dezimalgrad).
  final String Function(double lat, double lon) format;

  const CoordinateFormatInfo(
    this.key,
    this.titleKey,
    this.parse,
    this.format, {
    this.parts = const [],
    this.subtypes = const [],
    this.parseMode = CoordinateParseMode.whole,
  });
}
