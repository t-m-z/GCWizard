/// Alphabete zum Verschieben von Buchstaben (ARC-027). Reihenfolge wie in der
/// alten App.
library;

import '../../src/result.dart';
import '../text/text.dart';

/// Auswahl aus `lettersField` → Großbuchstaben, jeder einmal.
const letterAlphabets = <String, String>{
  'az': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
  'de': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ',
  'da': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÆØÅ',
  'en': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÏ',
  'fr': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÀÂÉÈÊËÎÏÔÙÛÜŸÆŒÇ',
  'pl': 'AĄBCĆDEĘFGHIJKLŁMNŃOÓPRSŚTUWYZŹŻ',
  'es': 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ',
  'el': 'ΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩ',
  'el_accents': 'ΑΆΒΓΔΕΈΖΗΉΘΙΊΚΛΜΝΞΟΌΠΡΣΤΥΎΦΧΨΩΏ',
  'ru': 'АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ',
};

/// Buchstaben zu `lettersField` und `customLettersField`.
Result<String> lettersOf(String alphabet, String custom) {
  final letters =
      letterAlphabets[alphabet] ??
      toUpperCaseWithSZ(custom).split('').toSet().join();
  return letters.isEmpty
      ? const Err(
          AppException(
            'error_field_missing',
            fields: {'field': 'custom_alphabet'},
          ),
        )
      : Ok(letters);
}
