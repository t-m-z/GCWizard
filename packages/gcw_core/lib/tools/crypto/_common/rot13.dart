/// Gemeinsamer Code der Krypto-Tools (ARC-008: `<kategorie>/_common/`).
///
/// ROT-13 wird vom Einzeltool und vom Multitool gebraucht. Eine Kopie je Tool
/// wäre doppelte Pflege; ein Import quer über Tool-Ordner ist verboten.
library;

/// Verschiebt A–Z bzw. a–z um 13 Stellen; alles andere bleibt.
String rotate13(String input) => rotate(input, 13);

/// Verschiebt A–Z bzw. a–z um [shift] Stellen (0–25); alles andere bleibt.
String rotate(String input, int shift) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x41 && rune <= 0x5A) {
      buffer.writeCharCode(((rune - 0x41 + shift) % 26) + 0x41);
    } else if (rune >= 0x61 && rune <= 0x7A) {
      buffer.writeCharCode(((rune - 0x61 + shift) % 26) + 0x61);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
