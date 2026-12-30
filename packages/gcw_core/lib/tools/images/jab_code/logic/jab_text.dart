/// Text im JAB Code. Welche Zeichen die Bytes bedeuten, sagt der Code nicht.
library;

import 'dart:convert';
import 'dart:typed_data';

/// Byte 0xA4 ist in ISO 8859-15 das Eurozeichen; das eigene Zeichen dafür im
/// Verfahren („Mixed“, Code 23) hat dieselbe Nummer.
const _euro = 0xA4;

/// Text mit einem Byte je Zeichen, wo das eindeutig geht, sonst UTF-8.
Uint8List jabBytes(String text) {
  final units = [for (final rune in text.runes) rune == 0x20AC ? _euro : rune];
  if (units.every((unit) => unit < 256)) {
    final bytes = Uint8List.fromList(units);
    if (jabText(bytes) == text) return bytes;
  }
  return utf8.encode(text);
}

/// UTF-8, wenn [bytes] das sind, sonst ein Byte je Zeichen.
String jabText(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return String.fromCharCodes([
      for (final byte in bytes) byte == _euro ? 0x20AC : byte,
    ]);
  }
}
