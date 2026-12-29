import 'package:gc_wizard/tools/crypto_and_encodings/substitution/logic/substitution.dart';
import 'package:gc_wizard/tools/science_and_technology/numeral_bases/logic/numeral_bases.dart';
import 'package:gc_wizard/utils/alphabets.dart';
import 'package:gc_wizard/utils/string_utils.dart';

/*
 * Main idea of algorithm:
 * Kenny's Code works as follows: mmm, mmp, mmf, mpm, mpp, mpf, mfm, mfp, mff, pmm, ...
 * If you changed m = 0, p = 1, f = 2, you'd simply get 0, 1, 2, 10, 11, 12, 20, 21, 22, 100, ...
 * which equals the numeral system based 3.
 *
 * So it makes sense to convert the letters in to the integer values. These can be converted
 * into decimal system, which results in 0, 1, 2, 3, 4, 5, 6, 7, 8...
 * These values can be converted into their alphabet values (adding +1, naturally).
 */

String encryptKenny(String input, List<String> replaceCharacters, bool caseSensitive) {
  if (input.isEmpty) return '';

  if (replaceCharacters.length < 3) return '';

  Map<String, String> substitutions = {};
  for (int i = 0; i <= 2; i++) {
    substitutions.putIfAbsent(i.toString(), () => replaceCharacters[i]);
  }

  input = normalizeUmlauts(input);

  var output = '';
  RegExp regExp = RegExp(r'[A-Za-z]');
  input.split('').forEach((letter) {
    if (!letter.startsWith(regExp)) {
      output += letter;
      return;
    }
    var value = convertBase((alphabet_AZ[letter.toUpperCase()]! - 1).toString(), 10, 3).padLeft(3, '0');
    value = substitution(value, substitutions);
    if (caseSensitive) {
      if (isUpperCase(letter)) {
        value = value[0].toUpperCase() + value.substring(1).toLowerCase();
      } else {
        value = value.toLowerCase();
      }
    }
    output += value;
  });
  return output;
}

/*
 * For decoding, the method searches for valid letter triples. mmam wouldn't be valid, for example,
 * these letter will be ignored.
 * If theres a valid triple found, it will be converted in the way decribed above.
 *
 * The key mustn't be m, p and f, but can be any strings you like. Upper and lower case of the key are ignored.
 */
String decryptKenny(String input, List<String>? replaceCharacters, bool caseSensitive) {
  if (input.isEmpty) return '';

  if (replaceCharacters == null || replaceCharacters.length < 3) return '';

  var keys = replaceCharacters.sublist(0, 3);
  if (keys.any((key) => key.isEmpty)) return '';

  // longer keys first, because a key can be the start of another key
  var order = [0, 1, 2]..sort((a, b) => keys[b].length.compareTo(keys[a].length));

  int? keyAt(int position) {
    for (var index in order) {
      var end = position + keys[index].length;
      if (end <= input.length && input.substring(position, end).toLowerCase() == keys[index].toLowerCase()) {
        return index;
      }
    }
    return null;
  }

  var output = '';
  int position = 0;
  while (position < input.length) {
    int end = position;
    int value = 0;
    int count = 0;
    while (count < 3) {
      var key = keyAt(end);
      if (key == null) break;
      value = value * 3 + key;
      end += keys[key].length;
      count++;
    }

    if (count == 3 && value < 26) {
      var letter = alphabet_AZIndexes[value + 1]!;
      output += caseSensitive && !isUpperCase(input[position]) ? letter.toLowerCase() : letter;
      position = end;
    } else {
      // not a letter: keep the original text
      if (count < 3) end = position + 1;
      var original = input.substring(position, end);
      // ('ß').toUpperCase() => 'SS' in browsers
      output += caseSensitive || original == 'ß' ? original : original.toUpperCase();
      position = end;
    }
  }

  return output;
}
