/// Aufbau und Rechenweg je Nummer (TOOL-013, EXT-037). ID und Textschlüssel
/// stehen in `members_data.dart`.
library;

import 'check_digit_member.dart';
import 'euro_notes.dart';
import 'iban_data.dart';

const Map<String, CheckDigitMember> checkDigitNumbers = {
  'creditcard': _LastDigit(
    [12, 13, 14, 15, 16, 17, 18, 19],
    _luhn,
    groups: _groupsOfFour,
  ),
  'de_taxid': _LastDigit([11], _mod11and10),
  'ean': _LastDigit([8, 13, 14, 18], _gs1),
  'euro': _EuroNote(),
  'iban': Iban(),
  'imei': _LastDigit([15], _luhn),
  'isbn': _LastDigit([10, 13], _isbn, tenEndsWithX: true),
  'uic': _LastDigit([12], _luhn, groups: _uicGroups),
};

/// Nummer aus Ziffern, deren letzte Stelle die Prüfziffer ist.
final class _LastDigit extends CheckDigitMember {
  final List<int> _lengths;
  final String Function(String body) _checkDigit;
  final String Function(String number)? groups;

  /// ISBN-10: Die Prüfziffer kann auch X sein.
  final bool tenEndsWithX;

  const _LastDigit(
    this._lengths,
    this._checkDigit, {
    this.groups,
    this.tenEndsWithX = false,
  });

  @override
  int checkStart(int length) => length - 1;

  @override
  String lengths(String number) => _lengths.length > 4
      ? '${_lengths.first}–${_lengths.last}'
      : _lengths.join(', ');

  @override
  List<String>? characters(String number) => _lengths.contains(number.length)
      ? [
          for (var i = 1; i < number.length; i++) digits,
          tenEndsWithX && number.length == 10 ? '${digits}X' : digits,
        ]
      : null;

  @override
  String complete(String number) {
    final body = number.substring(0, number.length - 1);
    return body + _checkDigit(body);
  }

  @override
  String format(String number) => groups?.call(number) ?? number;
}

String _groupsOfFour(String number) =>
    number.replaceAllMapped(RegExp('.{4}(?=.)'), (m) => '${m[0]} ');

String _uicGroups(String number) =>
    '${number.substring(0, 2)} ${number.substring(2, 4)} '
    '${number.substring(4, 8)} ${number.substring(8, 11)}-${number[11]}';

/// Von rechts zählt jede zweite Ziffer doppelt, zweistellige Produkte zählen als
/// Quersumme (Luhn). Gilt für Kreditkarte, IMEI und UIC.
String _luhn(String body) {
  var sum = 0;
  for (var i = 0; i < body.length; i++) {
    final digit = int.parse(body[body.length - 1 - i]);
    final product = i.isEven ? 2 * digit : digit;
    sum += product ~/ 10 + product % 10;
  }
  return '${(10 - sum % 10) % 10}';
}

/// Von rechts abwechselnd dreifach und einfach (GS1). Gilt für EAN, GTIN, SSCC
/// und ISBN-13.
String _gs1(String body) {
  var sum = 0;
  for (var i = 0; i < body.length; i++) {
    sum += (i.isEven ? 3 : 1) * int.parse(body[body.length - 1 - i]);
  }
  return '${(10 - sum % 10) % 10}';
}

String _isbn(String body) {
  if (body.length != 9) return _gs1(body);
  var sum = 0;
  for (var i = 0; i < 9; i++) {
    sum += (i + 1) * int.parse(body[i]);
  }
  return sum % 11 == 10 ? 'X' : '${sum % 11}';
}

/// ISO/IEC 7064, MOD 11,10.
String _mod11and10(String body) {
  var product = 10;
  for (final digit in body.split('')) {
    var sum = (int.parse(digit) + product) % 10;
    if (sum == 0) sum = 10;
    product = 2 * sum % 11;
  }
  return '${(11 - product) % 10}';
}

/// Seriennummer einer Euro-Banknote: ein Buchstabe und elf Ziffern (erste
/// Serie) oder zwei Buchstaben und zehn Ziffern.
final class _EuroNote extends CheckDigitMember {
  const _EuroNote();

  @override
  int checkStart(int length) => length - 1;

  @override
  String lengths(String number) => '12';

  @override
  List<String>? characters(String number) => number.length == 12
      ? [letters, digits + letters, for (var i = 2; i < 12; i++) digits]
      : null;

  /// Buchstaben zählen mit ihrer Stelle im Alphabet; die Summe aller Stellen
  /// lässt beim Teilen durch 9 in der ersten Serie 8 übrig, in der zweiten 7.
  @override
  String complete(String number) {
    var sum = 0;
    var target = 9;
    for (final character in number.substring(0, 11).split('')) {
      final letter = letters.indexOf(character);
      if (letter >= 0) target--;
      sum += letter >= 0 ? letter + 1 : int.parse(character);
    }
    final digit = (target - sum) % 9;
    return number.substring(0, 11) + '${digit == 0 ? 9 : digit}';
  }

  @override
  bool isValid(String number) =>
      (letters.contains(number[1]) ? euroPrinters : euroCountries).containsKey(
        number[0],
      ) &&
      super.isValid(number);
}

final class Iban extends CheckDigitMember {
  const Iban();

  @override
  int checkStart(int length) => 2;

  @override
  int get checkLength => 2;

  /// Das Land bleibt, sonst passte fast immer irgendein anderes.
  @override
  int get firstChangeable => 4;

  @override
  String lengths(String number) =>
      '${ibanCountries[_country(number)]?.length ?? '5–34'}';

  static String _country(String number) =>
      number.length < 2 ? '' : number.substring(0, 2);

  /// Bei unbekanntem Land zählt nur der allgemeine Aufbau.
  @override
  List<String>? characters(String number) {
    final country = ibanCountries[_country(number)];
    final fits = country == null
        ? number.length >= 5 && number.length <= 34
        : number.length == country.length;
    if (!fits) return null;
    return [
      letters,
      letters,
      digits,
      digits,
      if (country == null)
        for (var i = 4; i < number.length; i++) digits + letters
      else
        for (final block in country.blocks)
          for (var i = 0; i < block.length; i++) block.characters,
    ];
  }

  @override
  Iterable<String> expand(String pattern) {
    if (!_country(pattern).contains(missing)) return [pattern];
    final country = RegExp(_country(pattern).replaceAll(missing, '.'));
    return [
      for (final MapEntry(:key, :value) in ibanCountries.entries)
        if (value.length == pattern.length && country.hasMatch(key))
          key + pattern.substring(2),
    ];
  }

  @override
  String complete(String number) {
    final country = number.substring(0, 2);
    final account = number.substring(4);
    final check = 98 - _mod97('$account${country}00');
    return country + '$check'.padLeft(2, '0') + account;
  }

  /// Wie in der alten App zählt nur der Rest 1.
  @override
  bool isValid(String number) =>
      _mod97(number.substring(4) + number.substring(0, 4)) == 1;

  @override
  String format(String number) => _groupsOfFour(number);

  /// Buchstaben zählen als 10 bis 35.
  static int _mod97(String text) {
    var rest = 0;
    for (final character in text.split('')) {
      final value = int.parse(character, radix: 36);
      rest = (rest * (value < 10 ? 10 : 100) + value) % 97;
    }
    return rest;
  }
}
