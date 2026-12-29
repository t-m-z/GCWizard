/// UFI, der eindeutige Rezepturidentifikator (ARC-027).
///
/// Quelle: UFI Developer's Manual der ECHA. 74 Bits: 28 für die Rezeptur, 4 für
/// die Ländergruppe, 41 für Land und Nummer, 1 für die Version.
library;

import '../../src/result.dart';
import '../numeral_bases/numeral_bases.dart';

/// Ein Land mit dem Muster seiner Umsatzsteuer-ID (ohne Länderkürzel).
final class UfiCountry {
  const UfiCountry(
    this.id,
    this.pattern, {
    required this.group,
    required this.bits,
    required this.code,
  });

  final String id;
  final String pattern;
  final int group;

  /// So viele Bits belegt [code].
  final int bits;
  final int code;

  bool matches(String vat) => RegExp('^(?:$pattern)\$').hasMatch(vat);
}

const ufiCountries = [
  UfiCountry('FR', r'[0-9A-Z]{2}[0-9]{9}', group: 1, bits: 0, code: 0),
  UfiCountry(
    'GB',
    r'[0-9]{9}([0-9]{3})?|[A-Z]{2}[0-9]{3}',
    group: 2,
    bits: 0,
    code: 0,
  ),
  UfiCountry(
    'XN',
    r'[0-9]{9}([0-9]{3})?|[A-Z]{2}[0-9]{3}',
    group: 2,
    bits: 0,
    code: 0,
  ),
  UfiCountry('LT', r'[0-9]{9}|[0-9]{12}', group: 3, bits: 1, code: 0),
  UfiCountry('SE', r'[0-9]{12}', group: 3, bits: 1, code: 1),
  UfiCountry('HR', r'[0-9]{11}', group: 4, bits: 4, code: 0),
  UfiCountry('IT', r'[0-9]{11}', group: 4, bits: 4, code: 1),
  UfiCountry('LV', r'[0-9]{11}', group: 4, bits: 4, code: 2),
  UfiCountry('NL', r'[0-9]{9}B[0-9]{2}', group: 4, bits: 4, code: 3),
  UfiCountry('BG', r'[0-9]{9,10}', group: 5, bits: 7, code: 0),
  UfiCountry('CZ', r'[0-9]{8,10}', group: 5, bits: 7, code: 1),
  UfiCountry(
    'IE',
    r'[0-9][A-Z*+][0-9]{5}[A-Z]|[0-9]{7}[A-Z]{1,2}',
    group: 5,
    bits: 7,
    code: 2,
  ),
  UfiCountry('ES', r'[0-9A-Z][0-9]{7}[0-9A-Z]', group: 5, bits: 7, code: 3),
  UfiCountry('PL', r'[0-9]{10}', group: 5, bits: 7, code: 4),
  UfiCountry('RO', r'[0-9]{2,10}', group: 5, bits: 7, code: 5),
  UfiCountry('SK', r'[0-9]{10}', group: 5, bits: 7, code: 6),
  UfiCountry('CY', r'[0-9]{8}[A-Z]', group: 5, bits: 7, code: 7),
  UfiCountry('IS', r'[A-Z0-9]{6}', group: 5, bits: 7, code: 8),
  UfiCountry('BE', r'0[0-9]{9}', group: 5, bits: 7, code: 9),
  UfiCountry('DE', r'[0-9]{9}', group: 5, bits: 7, code: 10),
  UfiCountry('EE', r'[0-9]{9}', group: 5, bits: 7, code: 11),
  UfiCountry('GR', r'[0-9]{9}', group: 5, bits: 7, code: 12),
  UfiCountry('NO', r'[0-9]{9}', group: 5, bits: 7, code: 13),
  UfiCountry('PT', r'[0-9]{9}', group: 5, bits: 7, code: 14),
  UfiCountry('AT', r'U[0-9]{8}', group: 5, bits: 7, code: 15),
  UfiCountry('DK', r'[0-9]{8}', group: 5, bits: 7, code: 16),
  UfiCountry('FI', r'[0-9]{8}', group: 5, bits: 7, code: 17),
  UfiCountry('HU', r'[0-9]{8}', group: 5, bits: 7, code: 18),
  UfiCountry('LU', r'[0-9]{8}', group: 5, bits: 7, code: 19),
  UfiCountry('MT', r'[0-9]{8}', group: 5, bits: 7, code: 20),
  UfiCountry('SI', r'[0-9]{8}', group: 5, bits: 7, code: 21),
  UfiCountry('LI', r'[0-9]{5}', group: 5, bits: 7, code: 22),
];

const _base31 = '0123456789ACDEFGHJKMNPQRSTUVWXY';
const _alphanumeric = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Stelle im UFI (ohne Prüfzeichen) je Stelle der Zahl zur Basis 31.
const _order = [5, 4, 3, 7, 2, 8, 9, 10, 1, 0, 11, 6, 12, 13, 14];

const maxUfiFormulation = 268435455;

/// Der UFI zu einer Umsatzsteuer-ID oder, ohne [country], zu einem
/// Unternehmensschlüssel. `null`, wenn die Nummer nicht passt.
String? encodeUfi(UfiCountry? country, String number, int formulation) {
  final BigInt value;
  if (country == null) {
    if (!RegExp(r'^[0-9]{1,13}$').hasMatch(number)) return null;
    value = BigInt.parse(number);
    if (value.bitLength > 41) return null;
  } else {
    if (!country.matches(number)) return null;
    value = _vatValue(country.id, number);
  }
  final bits = country?.bits ?? 0;
  var payload = BigInt.from(formulation);
  payload = (payload << 4) + BigInt.from(country?.group ?? 0);
  payload = (payload << bits) + BigInt.from(country?.code ?? 0);
  payload = (payload << (41 - bits)) + value;
  final digits = convertIntToBase(
    '${payload << 1}',
    31,
    outputAlphabet: _base31,
  ).padLeft(15, '0');
  final ordered = [for (final index in _order) digits[index]].join();
  final check = _base31[-_checksum('0$ordered') % 31];
  return '$check$ordered'.replaceAllMapped(
    RegExp('.{4}(?!\$)'),
    (match) => '${match[0]}-',
  );
}

int _checksum(String ufi) {
  var sum = 0;
  for (var i = 0; i < ufi.length; i++) {
    sum += (i + 1) * _base31.indexOf(ufi[i]);
  }
  return sum % 31;
}

typedef Ufi = ({UfiCountry? country, String number, int formulation});

Result<Ufi> decodeUfi(String text, String field) {
  Err<Ufi> error(String code) =>
      Err(AppException(code, fields: {'field': field}));
  final ufi = text.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  if (ufi.length != 16) return error('error_ufi_length');
  if (ufi.split('').any((char) => !_base31.contains(char))) {
    return error('error_ufi_characters');
  }
  if (_checksum(ufi) != 0) return error('error_ufi_checksum');
  final digits = List.filled(15, '0');
  for (final (position, index) in _order.indexed) {
    digits[index] = ufi[position + 1];
  }
  final payload = BigInt.parse(
    convertBaseToInt(digits.join(), 31, inputAlphabet: _base31),
  );
  int read(int shift, int bits) =>
      ((payload >> shift) & ((BigInt.one << bits) - BigInt.one)).toInt();
  if (payload.bitLength > 74 || payload.isOdd)
    return error('error_ufi_content');
  final formulation = read(46, 28);
  final group = read(42, 4);
  if (group == 0) {
    return Ok((
      country: null,
      number: '${(payload >> 1) & ((BigInt.one << 41) - BigInt.one)}',
      formulation: formulation,
    ));
  }
  for (final country in ufiCountries) {
    final rest = 41 - country.bits;
    if (country.group != group ||
        country.code != read(1 + rest, country.bits)) {
      continue;
    }
    final number = _vatNumber(
      country.id,
      (payload >> 1) & ((BigInt.one << rest) - BigInt.one),
    );
    if (!country.matches(number)) break;
    return Ok((country: country, number: number, formulation: formulation));
  }
  return error('error_ufi_content');
}

int _index(String char) => _alphanumeric.indexOf(char);

int _letter(String char) => _index(char) - 10;

final _government = BigInt.one << 40;
final _irelandNew = BigInt.one << 33;

/// Die Zahl zu einer Umsatzsteuer-ID, die zum Muster ihres Landes passt.
BigInt _vatValue(String country, String vat) {
  BigInt join(int prefix, String digits) =>
      BigInt.parse('$prefix${digits.isEmpty ? '0' : digits}');
  final last = vat.length - 1;
  switch (country) {
    case 'FR':
      return join(36 * _index(vat[0]) + _index(vat[1]), vat.substring(2));
    case 'ES':
      return join(
        36 * _index(vat[0]) + _index(vat[last]),
        vat.substring(1, last),
      );
    case 'CY':
      return join(_letter(vat[last]), vat.substring(0, last));
    case 'GB' || 'XN':
      return vat.length == 5
          ? join(26 * _letter(vat[0]) + _letter(vat[1]), vat.substring(2))
          : _government + BigInt.parse(vat);
    case 'IS':
      return BigInt.parse(vat, radix: 36);
    case 'IE' when _isDigit(vat[1]):
      final second = vat.length == 8 ? 0 : _letter(vat[8]);
      return _irelandNew +
          join(26 * second + _letter(vat[7]), vat.substring(0, 7));
    case 'IE':
      final first = switch (vat[1]) {
        '+' => 26,
        '*' => 27,
        final char => _letter(char),
      };
      return join(26 * first + _letter(vat[7]), vat[0] + vat.substring(2, 7));
    default:
      return BigInt.parse(vat.replaceAll(RegExp('[^0-9]'), ''));
  }
}

bool _isDigit(String char) => _index(char) >= 0 && _index(char) < 10;

/// Die Umkehrung von [_vatValue]. Ob das Ergebnis zum Muster passt, prüft der
/// Aufrufer.
String _vatNumber(String country, BigInt value) {
  // Die letzten Ziffern und der Wert davor.
  (int, String) split(int digits, [BigInt? number]) {
    final text = '${number ?? value}'.padLeft(digits + 1, '0');
    final end = text.length - digits;
    return (int.parse(text.substring(0, end)), text.substring(end));
  }

  String pair(int prefix, String Function(int) char, int base) =>
      char(prefix ~/ base) + char(prefix % base);
  String alphanumeric(int index) => index < 36 ? _alphanumeric[index] : '?';
  String letter(int index) => index < 26 ? _alphanumeric[index + 10] : '?';

  switch (country) {
    case 'FR':
      final (prefix, digits) = split(9);
      return pair(prefix, alphanumeric, 36) + digits;
    case 'ES':
      final (prefix, digits) = split(7);
      final chars = pair(prefix, alphanumeric, 36);
      return chars[0] + digits + chars[1];
    case 'CY':
      final (prefix, digits) = split(8);
      return digits + letter(prefix);
    case 'GB' || 'XN':
      if (value >= _government) {
        final text = '${value - _government}';
        return text.padLeft(text.length <= 9 ? 9 : 12, '0');
      }
      final (prefix, digits) = split(3);
      return pair(prefix, letter, 26) + digits;
    case 'IS':
      return value.toRadixString(36).toUpperCase().padLeft(6, '0');
    case 'IE' when value >= _irelandNew:
      final (prefix, digits) = split(7, value - _irelandNew);
      final second = prefix ~/ 26;
      return digits + letter(prefix % 26) + (second == 0 ? '' : letter(second));
    case 'IE':
      final (prefix, digits) = split(6);
      final first = switch (prefix ~/ 26) {
        26 => '+',
        27 => '*',
        final index => letter(index),
      };
      return digits[0] + first + digits.substring(1) + letter(prefix % 26);
    case 'AT':
      return 'U${'$value'.padLeft(8, '0')}';
    case 'NL':
      final text = '$value'.padLeft(11, '0');
      return '${text.substring(0, 9)}B${text.substring(9)}';
    case 'LT':
      return '$value'.padLeft(value < BigInt.from(1000000000) ? 9 : 12, '0');
    default:
      return '$value'.padLeft(_minDigits[country]!, '0');
  }
}

/// So viele Ziffern hat eine Nummer mindestens.
const _minDigits = {
  'SE': 12,
  'HR': 11,
  'IT': 11,
  'LV': 11,
  'BG': 9,
  'CZ': 8,
  'PL': 10,
  'RO': 2,
  'SK': 10,
  'BE': 10,
  'DE': 9,
  'EE': 9,
  'GR': 9,
  'NO': 9,
  'PT': 9,
  'DK': 8,
  'FI': 8,
  'HU': 8,
  'LU': 8,
  'MT': 8,
  'SI': 8,
  'LI': 5,
};
