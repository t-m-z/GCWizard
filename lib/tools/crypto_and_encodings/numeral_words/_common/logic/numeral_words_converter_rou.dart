part of 'package:gc_wizard/tools/crypto_and_encodings/numeral_words/_common/logic/numeral_words.dart';

OutputConvertToNumber _decodeROU(String element) {
  int? number = _readRomanianWord(_foldNumeralWord(element).trim().replaceAll(RegExp(r'\s+'), ' '));
  if (number == null) {
    return OutputConvertToNumber(number: 0, numbersystem: '', title: '', error: 'numeralwords_converter_error_rou');
  }
  return OutputConvertToNumber(number: number, numbersystem: number.toString(), title: '', error: '');
}

OutputConvertToNumeralWord _encodeROU(int currentNumber) {
  return OutputConvertToNumeralWord(
      numeralWord: _writeRomanian(currentNumber),
      targetNumberSystem: currentNumber.toString(),
      title: '',
      errorMessage: '');
}

int? _readRomanianWord(String text) => text == 'zero' ? 0 : _readRomanian(text);

const _romanianOnes = [
  '',
  'unu',
  'doi',
  'trei',
  'patru',
  'cinci',
  'şase',
  'şapte',
  'opt',
  'nouă',
  'zece',
  'unsprezece',
  'doisprezece',
  'treisprezece',
  'paisprezece',
  'cincisprezece',
  'şaisprezece',
  'şaptesprezece',
  'optsprezece',
  'nouăsprezece',
];
const _romanianTens = [
  '',
  '',
  'douăzeci',
  'treizeci',
  'patruzeci',
  'cincizeci',
  'şaizeci',
  'şaptezeci',
  'optzeci',
  'nouăzeci',
];

/// Vor „mii“ und „sute“ stehen die weiblichen Formen.
String _romanianBelow1000(int number, {required bool feminine}) {
  String one(int value) => feminine && value == 1
      ? 'una'
      : feminine && value == 2
      ? 'două'
      : _romanianOnes[value];
  final hundreds = number ~/ 100;
  final rest = number % 100;
  return [
    if (hundreds == 1) 'o sută',
    if (hundreds > 1)
      '${hundreds == 2 ? 'două' : _romanianOnes[hundreds]} sute',
    if (rest > 0 && rest < 20) one(rest),
    if (rest >= 20)
      '${_romanianTens[rest ~/ 10]}'
          '${rest % 10 == 0 ? '' : ' şi ${one(rest % 10)}'}',
  ].join(' ');
}

String _writeRomanian(int number) {
  if (number == 0) return 'zero';
  final thousands = number ~/ 1000;
  final rest = number % 1000;
  final de = thousands % 100 >= 20 || thousands % 100 == 0 ? ' de' : '';
  return [
    if (thousands == 1) 'o mie',
    if (thousands > 1)
      '${_romanianBelow1000(thousands, feminine: true)}$de mii',
    if (rest > 0) _romanianBelow1000(rest, feminine: false),
  ].join(' ');
}

final _romanianNumbers = () {
  final numbers = <String, int>{};
  for (var i = 1; i < 1000; i++) {
    for (final feminine in [false, true]) {
      numbers[_foldNumeralWord(_romanianBelow1000(i, feminine: feminine))
              .replaceAll(' ', '')] =
          i;
    }
  }
  return numbers;
}();

int? _readRomanian(String text) {
  final compact = text.replaceAll(RegExp('[ -]'), '');
  final match = RegExp(r'^(?:(oh?mie)|(.+?)(?:de)?mii)?(.*)$')
      .firstMatch(compact)!;
  final thousands = match[1] != null
      ? 1
      : match[2] == null
      ? 0
      : _romanianNumbers[match[2]];
  final rest = match[3]!.isEmpty ? 0 : _romanianNumbers[match[3]];
  if (thousands == null || rest == null || thousands + rest == 0) return null;
  return thousands * 1000 + rest;
}
