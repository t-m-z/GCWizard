import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/numeral_words/_common/logic/numeral_words.dart';
import 'package:gc_wizard/utils/string_utils.dart';

void main() {
  int read(String word, NumeralWordsLanguage language) => 
      decodeNumeralWordToNumber(language, removeAccents(word.toLowerCase())).number;
  String write(int number, NumeralWordsLanguage language) =>
      encodeNumberToNumeralWord(language, number).numeralWord;

  group('numeral_words_converter.write:', () {
    const inputsToExpected = [
      (NumeralWordsLanguage.KLI, 10000, "wa'netlh"),
      (NumeralWordsLanguage.KLI, 101, "wa'vatlh wa'"),
      (NumeralWordsLanguage.KLI, 1234567, "wa''uy' cha'bIp wejnetlh loSSaD vaghvatlh javmaH Soch"),
      (NumeralWordsLanguage.KLI, -5, 'vagh Dop'),
      (NumeralWordsLanguage.MAO, 90, 'iwa tekau'),
      (NumeralWordsLanguage.MAO, 110, 'kotahi rau tekau'),
      (NumeralWordsLanguage.MAO, 12345, 'tekau ma rua mano toru rau wha tekau ma rima'),
      (NumeralWordsLanguage.ROU, 1, 'unu'),
      (NumeralWordsLanguage.ROU, 21, 'douăzeci şi unu'),
      (NumeralWordsLanguage.ROU, 1000, 'o mie'),
      (NumeralWordsLanguage.ROU, 14698, 'paisprezece mii şase sute nouăzeci şi opt'),
    ];
    for (final (language, number, word) in inputsToExpected) {
      test('$language $number', () => expect(write(number, language), word));
    }
  });

  group('numeral_words_converter.read:', () {
    const inputsToExpected = [
      (NumeralWordsLanguage.NAVI, 'pxey', 3),
      (NumeralWordsLanguage.NAVI, 'pukap', 6),
      (NumeralWordsLanguage.NAVI, 'kinä', 7),
      (NumeralWordsLanguage.NAVI, 'zamun', 66),
      (NumeralWordsLanguage.MAO, 'tekau', 10),
      (NumeralWordsLanguage.MAO, 'kotahi rau tekau ma kore', 110),
      (NumeralWordsLanguage.KLI, "wa'SaD paghvatlh paghmaH wa'", 1001),
      (NumeralWordsLanguage.ROU, 'oh mie una', 1001),
    ];
    for (final (language, word, number) in inputsToExpected) {
      test('$language $word', () => expect(read(word, language), number));
    }
  });

  group('numeral_words_converter.roundTrip:', () {
    for (final MapEntry(key: language, value: range) in MIN_MAX_NUMBER.entries) {
      if (language == NumeralWordsLanguage.SHA) continue;
      test('$language', () {
        for (int number = range[0] < 0 ? 0 : range[0]; number <= range[1]; number += number ~/ 40 + 1) {
          final word = write(number, language);
          expect(read(word, language), number, reason: '$number $word');
        }
      });
    }
  });

  test('numeral_words.maps:', () {
    for (final MapEntry(key: language, value: words) in NUMERAL_WORDS.entries) {
      for (final word in words.keys) {
        expect(word.trim(), word, reason: '$language');
      }
    }
  });
}
