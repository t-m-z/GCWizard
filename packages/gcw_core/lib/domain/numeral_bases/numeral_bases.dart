/// Umrechnung zwischen Zahlensystemen (ARC-027, ADR-0026).
///
/// Gemeinsame Logik vieler Tools aus mehreren Kategorien. Gerechnet wird mit
/// ganzen Zahlen beliebiger Größe, auch die Nachkommastellen: Ein Wert ist hier
/// ein Bruch, kein `double`.
library;

import 'dart:math';

import '../../src/result.dart';

const _alphabet =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// So viele Nachkommastellen dürfen es sein, wenn der Wert damit genau stimmt.
const _exactPlaces = 50;

/// Rechnet die Dezimalzahl [input] in die Basis [destinationBase] um.
String convertIntToBase(
  String input,
  int destinationBase, {
  String? outputAlphabet,
}) => convertBase(input, 10, destinationBase, outputAlphabet: outputAlphabet);

/// Rechnet [input] aus der Basis [startBase] in eine Dezimalzahl um.
String convertBaseToInt(String input, int startBase, {String? inputAlphabet}) =>
    convertBase(input, startBase, 10, inputAlphabet: inputAlphabet);

/// Rechnet [input] von [startBase] nach [destinationBase] um.
///
/// Erlaubt sind Basen mit Betrag 2 bis Länge des Alphabets, auch negative. Bis
/// Basis 36 ist Groß-/Kleinschreibung egal. Ungültige Ziffern oder Basen
/// ergeben den leeren Text. Eine negative Zahl zu einer negativen Basis ist nicht
/// definiert und wirft eine [FormatException].
///
/// Nachkommastellen, die nicht aufgehen, sind gerundet: so genau wie die
/// Eingabe, mindestens auf 15 Dezimalstellen. Gerundete Zahlen ergeben beim
/// Zurückrechnen wieder die ursprüngliche.
String convertBase(
  String input,
  int startBase,
  int destinationBase, {
  String? inputAlphabet,
  String? outputAlphabet,
}) {
  final from = inputAlphabet ?? _alphabet;
  final to = outputAlphabet ?? _alphabet;
  if (startBase.abs() < 2 ||
      destinationBase.abs() < 2 ||
      startBase.abs() > from.length ||
      destinationBase.abs() > to.length) {
    return '';
  }
  var text = input.replaceAll(',', '.');
  if (startBase.abs() <= from.indexOf('a')) text = text.toUpperCase();
  final negative = text.startsWith('-');
  if (negative) text = text.substring(1);
  final parts = text.split('.');
  if (parts.length > 2 || parts.every((part) => part.isEmpty)) return '';

  final base = BigInt.from(startBase);
  var numerator = BigInt.zero;
  for (final char in parts.join().split('')) {
    final digit = from.indexOf(char);
    if (digit < 0 || digit >= startBase.abs()) return '';
    numerator = numerator * base + BigInt.from(digit);
  }
  if (negative && startBase < 0) {
    throw const FormatException(
      'Negative Values on negative bases are not defined',
    );
  }
  if (negative) numerator = -numerator;

  final places = parts.length == 2 ? parts[1].length : 0;
  if (places == 0) return _digits(numerator, destinationBase, to);
  var denominator = base.pow(places);
  if (denominator.isNegative) {
    numerator = -numerator;
    denominator = -denominator;
  }
  return _fraction(
    numerator,
    denominator,
    destinationBase,
    to,
    // Eine Stelle weniger als der Kehrwert der Eingabe, damit das
    // Zurückrechnen wieder die Eingabe ergibt.
    (places * log(startBase.abs()) / log(destinationBase.abs()) + 1e-9).floor(),
    longInput: places * log(startBase.abs()) >= 15 * ln10 - 1e-9,
  );
}

String _fraction(
  BigInt numerator,
  BigInt denominator,
  int destinationBase,
  String alphabet,
  int inputPlaces, {
  required bool longInput,
}) {
  final base = BigInt.from(destinationBase);
  String at(int places) => _placed(
    numerator * base.pow(places),
    denominator,
    places,
    base,
    alphabet,
  );
  final minimum = (15 * ln10 / log(destinationBase.abs()) - 1e-9).ceil();
  final rounded = at(max(inputPlaces, minimum));
  // Endet die Zahl vorher mit Nullen, war die Eingabe selbst schon gerundet.
  if (longInput || rounded.split('.').last.length < minimum - 2) {
    return rounded;
  }
  var scaled = numerator;
  for (var places = 0; places <= _exactPlaces; places++) {
    if (scaled % denominator == BigInt.zero) return at(places);
    scaled *= base;
  }
  return rounded;
}

/// [scaled] / [denominator] gerundet, das Komma [places] Stellen von rechts.
String _placed(
  BigInt scaled,
  BigInt denominator,
  int places,
  BigInt base,
  String alphabet,
) {
  final rounded =
      (scaled.abs() * BigInt.two + denominator) ~/ (denominator * BigInt.two);
  var digits = _digits(
    scaled.isNegative ? -rounded : rounded,
    base.toInt(),
    alphabet,
  );
  final sign = digits.startsWith('-') ? '-' : '';
  digits = digits.substring(sign.length).padLeft(places + 1, alphabet[0]);
  final whole = digits.substring(0, digits.length - places);
  var rest = digits.substring(digits.length - places);
  while (rest.endsWith(alphabet[0])) {
    rest = rest.substring(0, rest.length - 1);
  }
  return rest.isEmpty ? '$sign$whole' : '$sign$whole.$rest';
}

/// Die ganze Zahl [value] zur Basis [destinationBase].
String _digits(BigInt value, int destinationBase, String alphabet) {
  if (value == BigInt.zero) return alphabet[0];
  final base = BigInt.from(destinationBase);
  final negative = value.isNegative && destinationBase > 0;
  var rest = negative ? -value : value;
  final digits = <String>[];
  while (rest != BigInt.zero) {
    // Der Rest ist nie negativ, auch nicht bei negativer Basis.
    final digit = rest % base;
    digits.add(alphabet[digit.toInt()]);
    rest = (rest - digit) ~/ base;
  }
  return '${negative ? '-' : ''}${digits.reversed.join()}';
}

/// So viele Zeichen darf eine Eingabe haben; mehr dauert zu lange.
const maxNumeralBaseInput = 2000;

/// Die Zahlen in [text], getrennt durch Leerzeichen, Semikolon oder einen
/// Bindestrich hinter einer Ziffer. Jede muss zur Basis [base] passen.
Result<List<String>> numbersInBase(String text, int base, String field) {
  if (text.length > maxNumeralBaseInput) {
    return Err(
      AppException(
        'error_numeral_base_length',
        fields: {'field': field, 'max': maxNumeralBaseInput},
      ),
    );
  }
  final numbers = text
      .replaceAll('−', '-')
      .replaceAllMapped(RegExp('([0-9A-Za-z.,])-+'), (match) => '${match[1]} ')
      .split(RegExp(r'[;\s]+'))
      .where((number) => number.isNotEmpty)
      .toList();
  for (final number in numbers) {
    if (number.startsWith('-') && base < 0) {
      return Err(
        AppException(
          'error_numeral_base_negative',
          fields: {'field': field, 'number': number},
        ),
      );
    }
    if (convertBase(number, base, 10).isEmpty) {
      return Err(
        AppException(
          'error_numeral_base_number',
          fields: {'field': field, 'number': number, 'base': base},
        ),
      );
    }
  }
  return Ok(numbers);
}
