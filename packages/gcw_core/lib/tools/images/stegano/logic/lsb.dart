/// Nachricht in den niedrigsten Bits (LSB) der Farbwerte.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../../domain/aes/aes.dart';

/// Legt [message] in die niedrigsten Bits von [samples], das höchste Bit jedes
/// Bytes zuerst. Alle übrigen niedrigsten Bits werden 0.
void hideBytes(Uint8List samples, Uint8List message) {
  for (var i = 0; i < samples.length; i++) {
    final bit = i < message.length * 8 ? message[i >> 3] >> 7 - (i & 7) & 1 : 0;
    samples[i] = samples[i] & 0xFE | bit;
  }
}

/// Liest die niedrigsten Bits von [samples] ohne die leeren Bytes am Ende.
Uint8List readHiddenBytes(Uint8List samples) {
  final bytes = Uint8List((samples.length + 7) >> 3);
  for (var i = 0; i < samples.length; i++) {
    bytes[i >> 3] |= (samples[i] & 1) << 7 - (i & 7);
  }
  var end = bytes.length;
  while (end > 0 && bytes[end - 1] == 0) {
    end--;
  }
  return Uint8List.sublistView(bytes, 0, end);
}

/// Der Schlüssel als 32 Byte, hinten mit 0 aufgefüllt; `null`, wenn er länger
/// ist.
Uint8List? keyBytes(String key) {
  final bytes = utf8.encode(key);
  return bytes.length > 32 ? null : (Uint8List(32)..setAll(0, bytes));
}

/// Die Bytes, die ins Bild kommen. Wie in der alten App: ohne Schlüssel ein Byte
/// je Zeichen, mit Schlüssel verschlüsselt und als Base64. Nur wo ein Byte je
/// Zeichen nicht reicht, wird es UTF-8.
Uint8List packMessage(String message, Uint8List? key) => key != null
    ? ascii.encode(base64.encode(aesEncrypt(utf8.encode(message), key)))
    : message.codeUnits.every((unit) => unit < 0x100)
    ? latin1.encode(message)
    : utf8.encode(message);

/// Das Gegenstück zu [packMessage]; `null`, wenn der Schlüssel nicht passt.
String? unpackMessage(Uint8List bytes, Uint8List? key) {
  if (key == null) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes);
    }
  }
  try {
    final plain = aesDecrypt(base64.decode(latin1.decode(bytes)), key);
    return plain == null ? null : utf8.decode(plain);
  } on FormatException {
    return null;
  }
}
