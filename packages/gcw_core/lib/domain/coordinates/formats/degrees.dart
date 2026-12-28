/// Schreibweisen in Grad: Dezimalgrad, Grad und Dezimalminuten, Grad, Minuten
/// und Sekunden. Muster und Ausgabe stammen aus der alten App.
library;

import '../../../src/coords_types.dart';
import '../fixed_number.dart';

const _letter = '[A-ZÄÖÜ]';
const _minuteSign = "[\\s'´′`’‘]";
const _secondSign = '[\\s"″“”]';
const _delimiter = r'[\s,;/|\\]';

/// Zahl mit Nachkommastellen; um das Trennzeichen darf Leerraum stehen.
String _decimal(String digits) =>
    '($digits)\\s*?(?:\\s*?[.,]\\s*?(\\d+))?\\s*?';

const _degreeSign = r'\s*?[\s°]\s*?';
const _latSign = '([NS]$_letter*?|[+-])';
const _lonSign = '([EWO]$_letter*?|[+-])';

final _dec = _Notation('${_decimal(r'\d{1,3}')}[\\s°]?', units: 1);
final _dmm = _Notation(
  '(\\d{1,3})$_degreeSign${_decimal(r'[0-5]?\d')}$_minuteSign?',
  units: 2,
);
final _dms = _Notation(
  '(\\d{1,3})$_degreeSign([0-5]?\\d)\\s*?$_minuteSign\\s*?'
  '${_decimal(r'[0-5]?\d')}(?:$_secondSign|$_minuteSign{2})?',
  units: 3,
);

/// Eine Schreibweise mit Vorzeichen vor oder hinter den Zahlen. [units] ist
/// die Zahl der Stufen: Grad, Minuten, Sekunden.
final class _Notation {
  final int units;

  /// Je Schreibweise einmal für den Textanfang und einmal für den ganzen Text.
  final List<RegExp> trailing;
  final List<RegExp> leading;

  _Notation(String angle, {required this.units})
    : trailing = _both(
        '^\\s*?$angle\\s*?$_latSign'
        '\\s*?$_delimiter\\s*?$angle\\s*?$_lonSign\\s*?',
      ),
      leading = _both(
        '^\\s*?$_latSign?\\s*?$angle'
        '\\s*?$_delimiter\\s*?$_lonSign?\\s*?$angle\\s*?',
      );

  static List<RegExp> _both(String pattern) => [
    RegExp(pattern, caseSensitive: false),
    RegExp('$pattern\$', caseSensitive: false),
  ];

  Coordinate? parse(
    String input,
    CoordinateOptions options, {
    required bool whole,
  }) {
    final text = whole ? input.trim() : input;
    final index = whole ? 1 : 0;
    // Eine Seite belegt units + 1 Gruppen (Zahlen und Nachkommastellen) und
    // eine für das Vorzeichen.
    final side = units + 2;
    double latitude, longitude;
    if (trailing[index].firstMatch(text) case final match?) {
      latitude = _angle(match, 1, match.group(side));
      longitude = _angle(match, side + 1, match.group(2 * side));
    } else if (leading[index].firstMatch(text) case final match?) {
      latitude = _angle(match, 2, match.group(1));
      longitude = _angle(match, side + 2, match.group(side + 1));
    } else {
      return null;
    }
    // Eingegebenes muss gültig sein; Eingefügtes rechnet die App wie bisher um
    // (92° Nord liegt 2° hinter dem Pol).
    if (whole && (latitude.abs() > 90 || longitude.abs() > 180)) return null;
    return normalizeCoordinate(latitude, longitude);
  }

  double _angle(RegExpMatch match, int first, String? sign) {
    var value = 0.0;
    var divisor = 1.0;
    for (var i = 0; i < units; i++) {
      final last = i == units - 1;
      final digits = match.group(first + i)!;
      final fraction = last ? match.group(first + units) : null;
      value += double.parse('$digits.${fraction ?? 0}') / divisor;
      divisor *= 60;
    }
    final negative = sign != null && RegExp('^[SWsw-]').hasMatch(sign);
    return negative ? -value : value;
  }
}

Coordinate? parseDec(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) => _dec.parse(input, options, whole: whole);

Coordinate? parseDmm(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) => _dmm.parse(input, options, whole: whole);

Coordinate? parseDms(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) => _dms.parse(input, options, whole: whole);

/// `52.205` und `020.205` in zwei Zeilen.
String formatDec(Coordinate coordinate, CoordinateOptions options) =>
    '${formatFixed(coordinate.latitude, integers: 2, min: 3, max: 10)}\n'
    '${formatFixed(coordinate.longitude, integers: 3, min: 3, max: 10)}';

/// `N 52° 12.312'` und `E 020° 12.312'` in zwei Zeilen.
String formatDmm(Coordinate coordinate, CoordinateOptions options) =>
    _lines(coordinate, (value, width) {
      var degrees = value.floor();
      var minutes = formatFixed(
        (value - degrees) * 60,
        integers: 2,
        min: 3,
        max: 8,
      );
      // 59.999999999' rundet auf 60: Dann zählt der nächste Grad.
      if (minutes.startsWith('60')) {
        minutes = '00.000';
        degrees++;
      }
      return "${'$degrees'.padLeft(width, '0')}° $minutes'";
    });

/// `N 52° 12' 18.72"` und `E 020° 12' 18.72"` in zwei Zeilen.
String formatDms(Coordinate coordinate, CoordinateOptions options) =>
    _lines(coordinate, (value, width) {
      var degrees = value.floor();
      final rest = (value - degrees) * 60;
      var minutes = rest.floor();
      var seconds = formatFixed(
        (rest - minutes) * 60,
        integers: 2,
        min: 2,
        max: 6,
      );
      if (seconds.startsWith('60')) {
        seconds = '00.00';
        minutes++;
      }
      if (minutes == 60) {
        minutes = 0;
        degrees++;
      }
      return "${'$degrees'.padLeft(width, '0')}° "
          "${'$minutes'.padLeft(2, '0')}' $seconds\"";
    });

String _lines(
  Coordinate coordinate,
  String Function(double value, int width) angle,
) {
  final c = normalizeCoordinate(coordinate.latitude, coordinate.longitude);
  return '${c.latitude < 0 ? 'S' : 'N'} ${angle(c.latitude.abs(), 2)}\n'
      '${c.longitude < 0 ? 'W' : 'E'} ${angle(c.longitude.abs(), 3)}';
}
