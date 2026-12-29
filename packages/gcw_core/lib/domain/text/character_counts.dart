/// Zeichen eines Textes zählen, getrennt nach Art.
library;

import 'text.dart';

enum CharacterGroup { letters, digits, special, whitespace, control }

/// Leer- und Steuerzeichen: Kürzel und ein sichtbares Zeichen dafür.
const _invisible = {
  0x00: 'NUL \u{2400}',
  0x01: 'SOH \u{2401}',
  0x02: 'STX \u{2402}',
  0x03: 'ETX \u{2403}',
  0x04: 'EOT \u{2404}',
  0x05: 'ENQ \u{2405}',
  0x06: 'ACK \u{2406}',
  0x07: 'BEL \u{237E}',
  0x08: 'BS \u{232B}',
  0x09: 'TAB \u{21e5}',
  0x0A: 'LF \u{21B5}',
  0x0B: 'VT \u{240B}',
  0x0C: 'FF \u{21A1}',
  0x0D: 'CR \u{00B6}',
  0x0E: 'SO \u{240E}',
  0x0F: 'SI \u{240F}',
  0x10: 'DLE \u{2410}',
  0x11: 'DC1 \u{2411}',
  0x12: 'DC2 \u{2412}',
  0x13: 'DC3 \u{2413}',
  0x14: 'DC4 \u{2414}',
  0x15: 'NAK \u{2415}',
  0x16: 'SYN \u{2416}',
  0x17: 'ETB \u{2417}',
  0x18: 'CAN \u{2418}',
  0x19: 'EM \u{2419}',
  0x1A: 'SUB \u{241A}',
  0x1B: 'ESC \u{241B}',
  0x1C: 'FS \u{241C}',
  0x1D: 'GS \u{241D}',
  0x1E: 'RS \u{241E}',
  0x1F: 'US \u{241F}',
  0x20: 'SP \u{2423}',
  0x7F: 'DEL \u{232B}',
  0x85: 'NEL \u{21B5}',
};
const _whitespace = {0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x20, 0x85};

/// [char] lesbar, auch wenn es unsichtbar ist.
String visibleCharacter(String char) => switch (_invisible[char.runes.first]) {
  final name? =>
    '$name U+${char.runes.first.toRadixString(16).toUpperCase().padLeft(4, '0')}',
  null => char,
};

CharacterGroup characterGroup(String char) {
  final rune = char.runes.first;
  if (_whitespace.contains(rune)) return CharacterGroup.whitespace;
  if (_invisible.containsKey(rune)) return CharacterGroup.control;
  if (RegExp('[0-9]').hasMatch(char)) return CharacterGroup.digits;
  return RegExp(r'^[A-Za-z]+$').hasMatch(removeAccents(char))
      ? CharacterGroup.letters
      : CharacterGroup.special;
}

/// Zählt die Zeichen von [text] in der Reihenfolge ihres Auftretens.
Map<String, int> countCharacters(String text) {
  final counts = <String, int>{};
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    counts[char] = (counts[char] ?? 0) + 1;
  }
  return counts;
}

/// Wörter aus Buchstaben, Ziffern und Bindestrichen.
int countWords(String text) =>
    RegExp(r'[A-Za-z0-9\-ßẞ]+').allMatches(stripDiacritics(text)).length;
