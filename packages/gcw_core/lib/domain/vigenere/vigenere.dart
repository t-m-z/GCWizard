/// Vigenère-Chiffre mit wiederholtem Schlüssel oder Autokey (ARC-027).
///
/// Gemeinsame Logik für Vigenère und verwandte Tools, übernommen aus der alten
/// App (`crypto_and_encodings/vigenere`). Drei Fehler von dort sind berichtigt:
/// Der Schlüssel reicht auch dann bis zum Ende des Textes, wenn er Leer- oder
/// Satzzeichen enthält; ein unbrauchbarer Schlüssel wird gemeldet; beliebig
/// große Zahlen im Schlüssel sind erlaubt.
library;

import '../../src/result.dart';
import '../text/text.dart';

const latinLetters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Was geschieht, wenn der Schlüssel kürzer als der Text ist?
enum VigenereVariant {
  /// Der Schlüssel beginnt von vorn. Nur Buchstaben verbrauchen ihn.
  repeat,

  /// Wie [repeat], aber auch Leer- und Satzzeichen verbrauchen den Schlüssel.
  repeatAll,

  /// Der Schlüssel gilt einmal, der Rest des Textes bleibt, wie er ist.
  once,

  /// Der Klartext setzt den Schlüssel fort.
  autokey,
}

/// Verschiebungen aus einem Schlüssel: Buchstaben des Alphabets [letters]
/// (Großbuchstaben, der erste zählt [firstValue]) oder, wenn keine vorkommen,
/// ganze Zahlen wie in `3,4,5`. Leer, wenn der Schlüssel weder noch enthält.
List<int> vigenereShifts(String key, String letters, {int firstValue = 0}) {
  final shifts = [
    for (final char in toUpperCaseWithSZ(key).split(''))
      if (letters.contains(char))
        (letters.indexOf(char) + firstValue) % letters.length,
  ];
  if (shifts.isNotEmpty) return shifts;
  final length = BigInt.from(letters.length);
  return [
    for (final match in RegExp(r'-?\d+').allMatches(key))
      (BigInt.parse(match[0]!) % length).toInt(),
  ];
}

/// Verschlüsselt [input] oder entschlüsselt mit [decrypt]. [letters] sind die
/// Großbuchstaben des Alphabets, jeder einmal; [shifts] kommt aus
/// [vigenereShifts] und darf nicht leer sein. Andere Zeichen bleiben stehen,
/// Groß- und Kleinschreibung bleibt erhalten.
String vigenere(
  String input,
  List<int> shifts, {
  String letters = latinLetters,
  VigenereVariant variant = VigenereVariant.repeat,
  int firstValue = 0,
  bool decrypt = false,
}) {
  final autokey = variant == VigenereVariant.autokey;
  final positions = {for (var i = 0; i < letters.length; i++) letters[i]: i};
  final stream = [...shifts];
  final buffer = StringBuffer();
  var used = 0;
  for (var i = 0; i < input.length; i++) {
    final char = input[i];
    final position = positions[toUpperCaseWithSZ(char)];
    if (position == null) {
      buffer.write(char);
      if (variant == VigenereVariant.repeatAll) used++;
      continue;
    }
    final shift = switch (variant) {
      VigenereVariant.autokey => stream[used],
      VigenereVariant.once => used < stream.length ? stream[used] : 0,
      _ => stream[used % stream.length],
    };
    used++;
    final target = (position + (decrypt ? -shift : shift)) % letters.length;
    if (autokey) {
      stream.add((decrypt ? target : position) + firstValue);
    }
    final letter = letters[target];
    buffer.write(isUpperCase(char) ? letter : letter.toLowerCase());
  }
  return '$buffer';
}

/// Hat [key] weniger Zeichen, als [input] Buchstaben hat? Ein leerer Schlüssel
/// zählt nicht als zu kurz. Nur für [VigenereVariant.once] von Bedeutung.
bool vigenereKeyTooShort(
  String input,
  String key, {
  String letters = latinLetters,
}) {
  final shifts = vigenereShifts(key, letters).length;
  return shifts > 0 &&
      toUpperCaseWithSZ(input).split('').where(letters.contains).length >
          shifts;
}

/// [vigenere] mit einem Schlüssel, wie ihn jemand eintippt. Ein leerer lässt
/// den Text, wie er ist; ohne Buchstaben und Zahlen ist er ein Fehler im Feld
/// `key`.
Result<String> vigenereText(
  String input,
  String key, {
  String letters = latinLetters,
  VigenereVariant variant = VigenereVariant.repeat,
  int firstValue = 0,
  bool decrypt = false,
}) {
  if (key.trim().isEmpty) return Ok(input);
  final shifts = vigenereShifts(key, letters, firstValue: firstValue);
  if (shifts.isEmpty) {
    return const Err(
      AppException('error_vigenere_key', fields: {'field': 'key'}),
    );
  }
  return Ok(
    vigenere(
      input,
      shifts,
      letters: letters,
      variant: variant,
      firstValue: firstValue,
      decrypt: decrypt,
    ),
  );
}
