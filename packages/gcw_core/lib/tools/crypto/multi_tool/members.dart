/// Decoder des Multitools – Rechenfunktionen im Tool-Ordner (TOOL-020, T4).
///
/// Die Liste der Decoder (ID, Textschlüssel) steht als Daten in
/// `members_data.dart`; hier hängen nur die Funktionen an derselben ID.
/// Jeder Decoder nutzt seine sinnvollen Standardoptionen (ROT-13 ohne
/// Alphabetwahl), darum reicht eine Funktion `String → String`.
library;

import '../../../src/multitool.dart';
import '../_common/rot13.dart';

/// ID → Funktion. Jede ID aus `multiToolMembers` braucht genau einen Eintrag.
const Map<String, Decoder> multiToolDecoders = {
  'rot13': rotate13,
  'atbash': atbashText,
};

/// Atbash: A ↔ Z, B ↔ Y … (Spiegel des Alphabets).
String atbashText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x41 && rune <= 0x5A) {
      buffer.writeCharCode(0x5A - (rune - 0x41));
    } else if (rune >= 0x61 && rune <= 0x7A) {
      buffer.writeCharCode(0x7A - (rune - 0x61));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
