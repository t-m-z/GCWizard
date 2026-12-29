import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/braille/logic/braille.dart';

String _encode(String text, BrailleLanguage language) =>
    encodeBraille(text, language).displays.map((cell) => cell.isEmpty ? '-' : cell.join()).join(' ');

String _decode(String cells, BrailleLanguage language) => decodeBraille(cells.split(' '), language, true).chars.join();

void main() {
  for (final (language, text, cells) in const [
    (BrailleLanguage.DEU, 'die Häuser', '145 346 - 46 125 34 234 15 1235'),
    (BrailleLanguage.DEU, 'N 49 12.345', '45 1345 - 3456 145 24 - 3456 1 12 3 14 145 15'),
    (BrailleLanguage.DEU, 'Schule 3a', '46 156 136 123 15 - 3456 14 6 1'),
    (BrailleLanguage.DEU, '2 × 3 ÷ 4 * 5', '3456 12 - 4 236 - 3456 14 - 4 25 - 3456 145 - 6 35 - 3456 15'),
    (BrailleLanguage.DEU, 'a+b @', '1 4 235 12 - 4 345'),
    (BrailleLanguage.ENG, 'school add', '234 16 135 135 123 - 1 145 145'),
    (BrailleLanguage.ENG, 'The car', '6 2346 - 14 345'),
    (BrailleLanguage.ENG, 'rabbit, 1.5', '1235 1 23 24 2345 2 - 3456 1 256 15'),
    (BrailleLanguage.ENG, r'§ {x} \ «y»', '45 234 - 456 126 1346 456 345 - 456 16 - 456 236 13456 456 356'),
    (BrailleLanguage.FRA, 'a < b > c', '1 - 5 126 - 12 - 5 345 - 14'),
    (BrailleLanguage.FRA, '1+2 × 3', '3456 1 6 235 126 - 6 35 - 3456 14'),
    (BrailleLanguage.FRA, '(§ &)', '236 5 1234 - 5 123456 356'),
    (BrailleLanguage.EUR, 'Ave', '17 1236 15'),
  ]) {
    test('$language: $text', () {
      expect(_encode(text, language), cells);
      expect(_decode(cells, language), text);
    });
  }

  test('SIMPLE: number sign', () {
    expect(_decode('125 3456 145', BrailleLanguage.SIMPLE), 'H4');
  });

  test('ENG: unknown sign after the capital sign', () {
    expect(_decode('6 4', BrailleLanguage.ENG), isNotEmpty);
    expect(_decode('6 45', BrailleLanguage.ENG), isNotEmpty);
    expect(_decode('6 5', BrailleLanguage.ENG), isNotEmpty);
    expect(_decode('6 46 13', BrailleLanguage.ENG), isNotEmpty);
  });
}
