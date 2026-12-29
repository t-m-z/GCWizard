/// Vigenère-Chiffre: geprüfte Eingabe.
library;

import '../../../domain/vigenere/vigenere.dart';

typedef VigenereModel = ({
  String input,
  String key,
  VigenereVariant variant,
  int firstValue,
  String alphabet,
  String customAlphabet,
});
