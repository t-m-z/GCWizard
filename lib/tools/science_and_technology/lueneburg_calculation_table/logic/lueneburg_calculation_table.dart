import 'package:collection/collection.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/roman_numbers/roman_numbers/logic/roman_numbers.dart';
import 'package:gc_wizard/utils/collection_utils.dart';
import 'package:gc_wizard/utils/string_utils.dart';

enum LueneburgCalculationTableMode {ADD, SUBTRACT}

const _LUENEBURG_TABLE_KEYS_LEFT = [
  'ML5', 'ML6', 'ML7', 'ML8', 'ML9',
  'ML1', 'ML2', 'ML3', 'ML4',

  'DL2',
  'DL1',

  'CL5',
  'CL1', 'CL2', 'CL3', 'CL4',

  'LL2',
  'LL1',

  'XL5',
  'XL1', 'XL2', 'XL3', 'XL4',

  'VL2',
  'VL1',

  'IL5',
  'IL1', 'IL2', 'IL3', 'IL4',
];

const _LUENEBURG_TABLE_KEYS_RIGHT = [
  'MR1', 'MR2', 'MR3', 'MR4',
  'DR1',
  'CR1', 'CR2', 'CR3', 'CR4',
  'LR1',
  'XR1', 'XR2', 'XR3', 'XR4',
  'VR1',
  'IR1', 'IR2', 'IR3', 'IR4',
];

var _ROMAN_LETTERS = ['M', 'D', 'C', 'L', 'X', 'V', 'I'];
var _OVERSHOOTS = {'DD': 'M', 'CCCCC': 'D', 'LL': 'C', 'XXXXX': 'L', 'VV': 'X', 'IIIII': 'V'};

String _sortRomanLetterList(String romanLetters) {
  var list = romanLetters.split('').toList();
  list.sort((a, b) {
    return (_ROMAN_LETTERS.indexOf(a) <= _ROMAN_LETTERS.indexOf(b)) ? -1 : 1;
  });
  return list.join();
}

(String newSummand1, String newSummand2) _tableAdd(String summand1, String summand2) {

  var hasOvershoot = false;
  for (var overshoot in _OVERSHOOTS.entries) {
    if (summand1.contains(overshoot.key)) {
      summand1 = summand1.replaceFirst(overshoot.key, overshoot.value);
      hasOvershoot = true;
      break;
    }
  }

  if (!hasOvershoot && summand2.isNotEmpty) {
    var moveUpLetter = summand2[summand2.length - 1];
    summand2 = summand2.replaceFirst(moveUpLetter, '');
    summand1 += moveUpLetter;
    summand1 = _sortRomanLetterList(summand1);
  }

  return (summand1, summand2);
}

(String newMinuend, String newSubtrahend) _tableSubtract(String minuend, String subtrahend) {
  var roman1 = decodeRomanNumbers(minuend) ?? 0;
  var roman2 = decodeRomanNumbers(subtrahend) ?? 0;

  if (roman1 < roman2) {
    throw Exception('minuend less than subtrahend');
  }

  var overshoots = switchMapKeyValue(_OVERSHOOTS);

  for (var i = 0; i < _ROMAN_LETTERS.length; i++) {
    var letter = _ROMAN_LETTERS[i];

    var count2 = countOccurences(subtrahend, letter);
    if (count2 > 0) {
      var count1 = countOccurences(minuend, letter);
      if (count1 > 0) {
        minuend = minuend.replaceFirst(letter, '');
        subtrahend = subtrahend.replaceFirst(letter, '');
        break;
      } else {
        var moveDownLetter = '';
        var j = i;
        var countLetters = 0;
        while (j >= 0 && countLetters == 0) {
          moveDownLetter = _ROMAN_LETTERS[j];
          countLetters = countOccurences(minuend, moveDownLetter);
          if (countLetters > 0) {
            break;
          }
          j--;
        }
        if (countLetters > 0) {
          var str = minuend.split('').reversed.join();
          str = str.replaceFirst(moveDownLetter, overshoots[moveDownLetter]!);
          minuend = str.split('').reversed.join();
          break;
        } else {
          throw Exception('Unknown subtraction error');
        }
      }
    }
  }

  return (minuend, subtrahend);
}

String _romanValueFromData(Map<String, bool> data, bool left) {
  var _keys = left ? _LUENEBURG_TABLE_KEYS_LEFT : _LUENEBURG_TABLE_KEYS_RIGHT;
  var out = data.entries
    .where((entry) => _keys.contains(entry.key))
    .map((MapEntry<String, bool> entry) => entry.value ? entry.key[0] : '')
    .join();

  return _sortRomanLetterList(out);
}

Map<String, bool> _dataToTableData(String dataLeft, String dataRight) {
  var output = <String, bool>{};
  for (var letter in _ROMAN_LETTERS) {
    var countLetters = countOccurences(dataLeft, letter);
    for (int i = 1; i <= countLetters; i++) {
      output.putIfAbsent(letter + 'L$i', () => true);
    }
  }

  for (var letter in _ROMAN_LETTERS) {
    var countLetters = countOccurences(dataRight, letter);
    for (int i = 1; i <= countLetters; i++) {
      output.putIfAbsent(letter + 'R$i', () => true);
    }
  }

  return output;
}

Map<String, bool> calculateLueneburgTableNextStep(Map<String, bool> data, LueneburgCalculationTableMode mode) {
  var dataStrLeft = _romanValueFromData(data, true);
  var dataStrRight = _romanValueFromData(data, false);

  switch (mode) {
    case LueneburgCalculationTableMode.ADD:
      (dataStrLeft, dataStrRight) = _tableAdd(dataStrLeft, dataStrRight); break;
    case LueneburgCalculationTableMode.SUBTRACT:
      (dataStrLeft, dataStrRight) = _tableSubtract(dataStrLeft, dataStrRight); break;
  }

  return _dataToTableData(dataStrLeft, dataStrRight);
}

(int left, int right) calculateLueneburgTableValues(Map<String, bool> data) {
  int a = decodeRomanNumbers(_romanValueFromData(data, true)) ?? 0;
  int b = decodeRomanNumbers(_romanValueFromData(data, false)) ?? 0;
  return (a, b);
}

List<Map<String, bool>> calculateLueneburgTableAllSteps(Map<String, bool> data, LueneburgCalculationTableMode mode) {
  var steps = [Map<String, bool>.from(data)];

  var currentData = data;
  var change = true;
  while (change) {
    var nextStep = Map<String, bool>.from(calculateLueneburgTableNextStep(currentData, mode));
    if (MapEquality<String, bool>().equals(currentData, nextStep)) {
      change = false;
    } else {
      currentData = nextStep;
      steps.add(nextStep);
    }
  }

  return steps;
}

Map<String, bool> switchLueneburgTableSides(Map<String, bool> data) {
  var dataStrLeft = _romanValueFromData(data, true);
  var dataStrRight = _romanValueFromData(data, false);
  return _dataToTableData(dataStrRight, dataStrLeft);
}