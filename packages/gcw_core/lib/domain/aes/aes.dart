/// AES im Zählermodus (CTR) mit Auffüllen nach PKCS #7, Zähler ab 0. So
/// verschlüsselt auch das Paket `encrypt` der alten App, wenn man nichts
/// angibt. Außer `hashes.dart` die einzige Datei, die das Paket `pointycastle`
/// kennt (Wrapper-Pflicht, Q4).
library;

import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Verschlüsselt [data]; [key] hat 16, 24 oder 32 Byte.
Uint8List aesEncrypt(Uint8List data, Uint8List key) {
  final padding = 16 - data.length % 16;
  return _run(
    Uint8List(data.length + padding)
      ..setAll(0, data)
      ..fillRange(data.length, data.length + padding, padding),
    key,
  );
}

/// Das Gegenstück zu [aesEncrypt]; `null`, wenn [key] nicht passt.
Uint8List? aesDecrypt(Uint8List data, Uint8List key) {
  if (data.isEmpty || data.length % 16 != 0) return null;
  final plain = _run(data, key), padding = plain.last;
  if (padding < 1 || padding > 16) return null;
  final end = plain.length - padding;
  return plain.skip(end).every((byte) => byte == padding)
      ? plain.sublist(0, end)
      : null;
}

/// Im Zählermodus sind beide Richtungen dieselbe Rechnung.
Uint8List _run(Uint8List data, Uint8List key) =>
    (CTRStreamCipher(AESEngine())
          ..init(true, ParametersWithIV(KeyParameter(key), Uint8List(16))))
        .process(data);
