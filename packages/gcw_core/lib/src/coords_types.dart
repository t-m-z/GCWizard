/// Datentypen der Koordinatenformate (EXT-022).
///
/// Warum getrennt von `coords.dart`? Die Beitragsdateien importieren nur diese
/// Typen. Läge `coordinateFormats` in derselben Datei, entstünde ein Import-
/// Zyklus (coords → generiert → Beitrag → coords). So bleibt die Richtung klar.
library;

import 'coordinate.dart';
import 'ellipsoid.dart';

export 'coordinate.dart';
export 'ellipsoid.dart';

/// Wie ein Text erkannt wird: vollständig oder als Präfix (TL-114).
enum CoordinateParseMode { whole, prefix }

/// Ein Teilfeld eines Formats (EXT-022): Art und Label kommen aus Daten.
final class CoordinatePart {
  final String id;
  final String labelKey;
  final bool numeric;
  const CoordinatePart(this.id, this.labelKey, {this.numeric = false});
}

/// Ein Untertyp, z. B. ein Gauß-Krüger-System. Der Schlüssel ist der des
/// Formats mit Zusatz (TL-115).
final class CoordinateSubtype {
  final String key;
  final String titleKey;
  const CoordinateSubtype(this.key, this.titleKey);
}

/// Was ein Format außer dem Text braucht (EXT-023): Untertyp und Ellipsoid.
final class CoordinateOptions {
  final String? subtype;
  final Ellipsoid ellipsoid;
  const CoordinateOptions({this.subtype, this.ellipsoid = Ellipsoid.wgs84});
}

/// Liest einen Text. `null` = passt nicht zu diesem Format. [whole] verlangt,
/// dass der ganze Text die Koordinate ist; sonst genügt der Anfang.
typedef CoordinateParser = Coordinate? Function(
  String input,
  CoordinateOptions options, {
  required bool whole,
});

/// Schreibt eine Koordinate, wie das Format es vorsieht.
typedef CoordinateWriter = String Function(
  Coordinate coordinate,
  CoordinateOptions options,
);

/// Ein Format: Schlüssel, Titel, Teilfelder, Untertypen und Operationen.
final class CoordinateFormatInfo {
  final String key;
  final String titleKey;

  /// Teilfelder; leer = freie Texteingabe (z. B. Dezimal).
  final List<CoordinatePart> parts;

  /// Erlaubte Untertypen (z. B. GK 1 bis GK 5); leer = keine.
  final List<CoordinateSubtype> subtypes;

  /// Wie der Text erkannt wird (ganze Eingabe oder Präfix).
  final CoordinateParseMode parseMode;

  final CoordinateParser parse;
  final CoordinateWriter format;

  const CoordinateFormatInfo(
    this.key,
    this.titleKey,
    this.parse,
    this.format, {
    this.parts = const [],
    this.subtypes = const [],
    this.parseMode = CoordinateParseMode.whole,
  });

  /// Optionen mit dem ersten Untertyp, wenn [subtype] fehlt.
  CoordinateOptions options([String? subtype]) => CoordinateOptions(
    subtype: subtype ?? (subtypes.isEmpty ? null : subtypes.first.key),
  );

  /// Die Werte der Teilfelder für [coordinate], in der Reihenfolge von
  /// [parts]. Sie stecken alle im formatierten Text; Zeichen wie `°` und
  /// Beschriftungen wie `R:` gehören nicht dazu.
  List<String> partValues(Coordinate coordinate, CoordinateOptions options) =>
      coordinateTokens(format(coordinate, options))
          .where((token) => !token.endsWith(':'))
          .toList();
}

/// Zerlegt einen Koordinatentext an Leerraum und Gradzeichen.
List<String> coordinateTokens(String input) => input
    .replaceAll(RegExp('[°′″\'",]'), ' ')
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .toList();
