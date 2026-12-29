part of 'package:gc_wizard/tools/crypto_and_encodings/numeral_words/_common/logic/numeral_words.dart';

OutputConvertToNumber _decodeMaori(String element) {
  int? number = _readMaoriWord(_foldNumeralWord(element).trim().replaceAll(RegExp(r'\s+'), ' '));
  if (number == null) {
    return OutputConvertToNumber(number: 0, numbersystem: '', title: '', error: '');
  }
  return OutputConvertToNumber(number: number, numbersystem: '', title: '', error: '');
}

OutputConvertToNumeralWord _encodeMaori(int currentNumber) {
  return OutputConvertToNumeralWord(
      numeralWord: _writeMaori(currentNumber), targetNumberSystem: '', title: '', errorMessage: '');
}

int? _readMaoriWord(String text) => text == 'kore' ? 0 : _readMaori(text);

const _maoriOnes = [
  'kore',
  'tahi',
  'rua',
  'toru',
  'wha',
  'rima',
  'ono',
  'whitu',
  'waru',
  'iwa',
];
const _maoriUnits = [
  (1000000000, 'piriona'),
  (1000000, 'miriona'),
  (1000, 'mano'),
];

String _writeMaori(int number) {
  if (number == 0) return 'kore';
  final parts = <String>[];
  for (final (factor, unit) in _maoriUnits) {
    final count = number ~/ factor;
    if (count == 0) continue;
    parts.add('${count == 1 ? 'kotahi' : _maoriBelow1000(count)} $unit');
    number %= factor;
  }
  if (number > 0) parts.add(_maoriBelow1000(number));
  return parts.join(' ');
}

String _maoriBelow1000(int number) {
  final hundreds = number ~/ 100;
  final tens = number % 100 ~/ 10;
  final ones = number % 10;
  return [
    if (hundreds > 0) '${hundreds == 1 ? 'kotahi' : _maoriOnes[hundreds]} rau',
    if (tens == 1) 'tekau',
    if (tens > 1) '${_maoriOnes[tens]} tekau',
    if (ones > 0) '${tens > 0 ? 'ma ' : ''}${_maoriOnes[ones]}',
  ].join(' ');
}

final _maoriPart = () {
  final one = '(${['kotahi', ..._maoriOnes.skip(1)].join('|')})';
  return RegExp(
    '^(?:$one?(rau))?(?:$one?(tekau)(?:ma(?:kore|$one))?|(?:ma)?$one)?\$',
  );
}();

int? _readMaori(String text) {
  var rest = text.replaceAll(RegExp('[ -]'), '');
  if (rest.isEmpty) return null;
  var sum = 0;
  for (final (factor, unit) in _maoriUnits) {
    final at = rest.indexOf(unit);
    if (at < 0) continue;
    final count = at == 0 ? 1 : _readMaoriPart(rest.substring(0, at));
    if (count == null) return null;
    sum += count * factor;
    rest = rest.substring(at + unit.length);
  }
  if (rest.isEmpty) return sum;
  final last = _readMaoriPart(rest);
  return last == null ? null : sum + last;
}

int? _readMaoriPart(String text) {
  final match = _maoriPart.firstMatch(text);
  if (match == null || text.isEmpty) return null;
  int one(String? word) =>
      word == null || word == 'kotahi' ? 1 : _maoriOnes.indexOf(word);
  final ones = match[5] ?? match[6];
  return (match[2] == null ? 0 : one(match[1]) * 100) +
      (match[4] == null ? 0 : one(match[3]) * 10) +
      (ones == null ? 0 : one(ones));
}
