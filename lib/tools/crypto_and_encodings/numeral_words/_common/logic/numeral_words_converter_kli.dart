part of 'package:gc_wizard/tools/crypto_and_encodings/numeral_words/_common/logic/numeral_words.dart';

String _complexMultipleKlingon(String kliNumber) {
  return '€' + kliNumber.trim().replaceAll('-', '€').replaceAll(' ', '€') + '€ ';
}

String _decodeKlingonString(String element) {

  if (element.isEmpty) return '';
  if (element[0] == '€' && element[element.length - 1] == '€') {
    return _decodeMultipleKlingon(element.substring(1, element.length - 1));
  }
  if (element == 'chan') return 'numeralwords_e';
  if (element == "ting'ev" || element == "'evting" || element == 'maH') return 'numeralwords_w';
  if (element == "'oy'") return 'numeralwords_n';
  if (element == 'watlh') return 'numeralwords_s';
  if (element == 'ngev' || element == 'ghob') return '.';
  if (element == 'qoch') return '°';
  String result = element
      .replaceAll('pagh', '0')
      .replaceAll("wa'", '1')
      .replaceAll("cha'", '2')
      .replaceAll('wej', '3')
      .replaceAll('los', '4')
      .replaceAll('vagh', '5')
      .replaceAll('jav', '6')
      .replaceAll('soch', '7')
      .replaceAll('chorgh', '8')
      .replaceAll('hut', '9')
      .replaceAll('mah', '0')
      .replaceAll('vatlh', '00')
      .replaceAll('sad', '000')
      .replaceAll('sanid', '000')
      .replaceAll('netlh', '0000')
      .replaceAll('bip', '00000');
  return result;
}

String _decodeMultipleKlingon(String kliNumber) {
  kliNumber = kliNumber.trim();
  if (kliNumber.isEmpty) return '';
  int number = 0;
  kliNumber.split('€').forEach((element) {
    if (int.tryParse(_decodeKlingonString(element)) != null) number = number + int.parse(_decodeKlingonString(element));
  });
  return number.toString();
}

bool _isKlingon(String element) {
  if (element != '') {
    return (element
            .replaceAll(' ', '')
            .replaceAll('€', '')
            .replaceAll('pagh', '')
            .replaceAll("wa'", '')
            .replaceAll("cha'", '')
            .replaceAll('wej', '')
            .replaceAll('los', '')
            .replaceAll('vagh', '')
            .replaceAll('jav', '')
            .replaceAll('soch', '')
            .replaceAll('chorgh', '')
            .replaceAll('hut', '')
            .replaceAll('mah', '')
            .replaceAll('vatlh', '')
            .replaceAll('sad', '')
            .replaceAll('sanid', '')
            .replaceAll('netlh', '')
            .replaceAll('bip', '')
            .replaceAll('chan', '') ==
        '');
  } else {
    return false;
  }
}

OutputConvertToNumber _decodeKlingon(String element) {
  int? number = _readKlingon(_foldNumeralWord(element).trim().replaceAll(RegExp(r'\s+'), ' '));
  if (number == null) {
    return OutputConvertToNumber(number: 0, numbersystem: '', title: '', error: 'numeralwords_converter_error_klingon');
  }
  return OutputConvertToNumber(number: number, numbersystem: '', title: '', error: '');
}

OutputConvertToNumeralWord _encodeKlingon(int currentNumber) {
  return OutputConvertToNumeralWord(
      numeralWord: _writeKlingon(currentNumber), targetNumberSystem: '', title: '', errorMessage: '');
}

const _klingonDigits = [
  'pagh',
  "wa'",
  "cha'",
  'wej',
  'loS',
  'vagh',
  'jav',
  'Soch',
  'chorgh',
  'Hut',
];
const _klingonUnits = [
  (1000000000, 'Saghan'),
  (1000000, "'uy'"),
  (100000, 'bIp'),
  (10000, 'netlh'),
  (1000, 'SaD'),
  (100, 'vatlh'),
  (10, 'maH'),
];

final _klingonPart = RegExp(
  '^(${_klingonDigits.map(_foldNumeralWord).join('|')})'
  r'(bip|netlh|sad|sanid|vatlh|mah)?[ -]?',
);

int? _readKlingon(String text) {
  if (text.endsWith(' dop')) {
    final value = _readKlingon(text.substring(0, text.length - 4));
    return value == null ? null : -value;
  }
  // Vor „'uy'“ und „Saghan“ steht eine ganze Zahl, sonst eine Ziffer.
  for (final (factor, word) in _klingonUnits.take(2)) {
    final unit = _foldNumeralWord(word);
    final at = text.indexOf(unit);
    if (at <= 0) continue;
    final most = _readKlingon(text.substring(0, at).trimRight());
    final right = text.substring(at + unit.length).trimLeft();
    final rest = right.isEmpty ? 0 : _readKlingon(right);
    if (most == null || rest == null || most >= 1000000 || rest >= factor) {
      return null;
    }
    return most * factor + rest;
  }
  var sum = 0;
  var last = 1000000;
  while (text.isNotEmpty) {
    final match = _klingonPart.firstMatch(text);
    if (match == null) return null;
    final unit = switch (match[2]) {
      null => 1,
      'sanid' => 1000,
      final name =>
        _klingonUnits.firstWhere((unit) => _foldNumeralWord(unit.$2) == name).$1,
    };
    if (unit >= last) return null;
    sum +=
        unit *
        _klingonDigits.indexWhere(
          (digit) => _foldNumeralWord(digit) == match[1],
        );
    last = unit;
    final rest = text.substring(match.end);
    // Ein Trennzeichen am Ende gehört nicht zur Zahl.
    if (rest.isEmpty && RegExp(r'[ -]$').hasMatch(text)) return null;
    text = rest;
  }
  return last == 1000000 ? null : sum;
}

String _writeKlingon(int number) {
  if (number < 0) return '${_writeKlingon(-number)} Dop';
  if (number < 10) return _klingonDigits[number];
  final parts = <String>[];
  var rest = number;
  for (final (factor, unit) in _klingonUnits) {
    final digit = rest ~/ factor;
    if (digit == 0) continue;
    parts.add(
      factor >= 1000000
          ? '${_writeKlingon(digit)}${digit < 10 ? '' : ' '}$unit'
          : '${_klingonDigits[digit]}$unit',
    );
    rest %= factor;
  }
  if (rest > 0) parts.add(_klingonDigits[rest]);
  return parts.join(' ');
}
