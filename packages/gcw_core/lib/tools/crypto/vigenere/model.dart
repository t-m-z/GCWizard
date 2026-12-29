/// Vigenère-Chiffre: geprüfte Eingabe.
library;

import '../../../domain/vigenere/vigenere.dart';

typedef VigenereModel = ({
  String input,
  String key,
  VigenereVariant variant,
  int firstValue,

  /// Großbuchstaben des Alphabets, jeder einmal; leer, wenn das eigene fehlt.
  String letters,
});
