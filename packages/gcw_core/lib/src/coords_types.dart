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

  /// Untertyp, wenn keiner gewählt ist; `null` = der erste.
  final String? defaultSubtype;

  /// Meldung, wenn sich ein Text nicht lesen lässt. Formate mit Prüfsumme oder
  /// engem Gebiet sagen damit, woran es liegen kann.
  final String errorKey;

  /// Übliche Schreibweise in Grad oder Metern, die zu jedem Ellipsoid passt.
  /// Die übrigen Formate gelten für WGS84 oder haben ihr eigenes
  /// Bezugssystem.
  final bool anyEllipsoid;

  /// Liest zwei beliebige Zahlen als Koordinate, etwa Rechts- und Hochwert.
  final bool bareNumbers;

  /// Wo das Format benutzt wird; `null` = überall. Zählt nur beim Erkennen:
  /// Zahlen, die einen Ort außerhalb ergeben, sind wohl anders gemeint.
  final CoordinateArea? area;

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
    this.defaultSubtype,
    this.errorKey = 'error_coordinate_invalid',
    this.anyEllipsoid = false,
    this.bareNumbers = false,
    this.area,
    this.parseMode = CoordinateParseMode.whole,
  });

  /// Dasselbe Format, das ohne Angabe [subtype] nimmt, z. B. aus den
  /// Einstellungen. Ein Untertyp, den es hier nicht gibt, ändert nichts.
  CoordinateFormatInfo withDefaultSubtype(String? subtype) =>
      subtypes.any((s) => s.key == subtype)
      ? CoordinateFormatInfo(
          key,
          titleKey,
          parse,
          format,
          parts: parts,
          subtypes: subtypes,
          defaultSubtype: subtype,
          errorKey: errorKey,
          anyEllipsoid: anyEllipsoid,
          bareNumbers: bareNumbers,
          area: area,
          parseMode: parseMode,
        )
      : this;

  /// Optionen mit dem üblichen Untertyp, wenn [subtype] fehlt.
  CoordinateOptions options([
    String? subtype,
    Ellipsoid ellipsoid = Ellipsoid.wgs84,
  ]) => CoordinateOptions(
    subtype: subtype ?? defaultSubtype ?? subtypes.firstOrNull?.key,
    ellipsoid: ellipsoid,
  );

  /// Die Werte der Teilfelder für [coordinate], in der Reihenfolge von
  /// [parts]. Sie stehen im formatierten Text vorn; Zeichen wie `°` und
  /// Beschriftungen wie `R:` gehören nicht dazu. Ein Format ohne Teilfelder
  /// liefert alles.
  List<String> partValues(Coordinate coordinate, CoordinateOptions options) {
    final values = coordinateTokens(format(coordinate, options))
        .where((token) => !token.endsWith(':'));
    return parts.isEmpty ? values.toList() : values.take(parts.length).toList();
  }

  /// Ob [text] ohne gewähltes Format hierher gehören kann. Eine Ziffer muss
  /// vorkommen, sonst wäre fast jedes Wort ein Bosch-Code.
  bool mayRead(String text) => _digit.hasMatch(text);

  /// Ob [coordinate] im Gebiet des Formats liegt.
  bool covers(Coordinate coordinate) => switch (area) {
    null => true,
    final a =>
      coordinate.latitude >= a.south &&
          coordinate.latitude <= a.north &&
          coordinate.longitude >= a.west &&
          coordinate.longitude <= a.east,
  };

  /// Ob [text] nur aus Zahlen besteht, obwohl jedes Zahlenpaar passt. Dann sagt
  /// ein Treffer allein noch nichts.
  bool isGuess(String text) => bareNumbers && !_letter.hasMatch(text);
}

final _digit = RegExp(r'\d');
final _letter = RegExp('[A-Za-z]');

/// Rechteck in Grad, in dem ein Format benutzt wird.
typedef CoordinateArea = ({
  double south,
  double north,
  double west,
  double east,
});

/// Zerlegt einen Koordinatentext an Leerraum und Gradzeichen.
List<String> coordinateTokens(String input) => input
    .replaceAll(RegExp('[°′″\'",]'), ' ')
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .toList();
