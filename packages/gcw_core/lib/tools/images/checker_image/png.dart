/// Minimaler PNG-Schreiber (nur Graustufen, 8 Bit, ohne Kompression).
///
/// Warum so klein? Das Beispiel soll **keine neue Abhängigkeit** brauchen
/// (Q4). Ein PNG besteht aus Signatur und Blöcken (`IHDR`, `IDAT`, `IEND`);
/// der Bilddatenblock ist ein zlib-Strom aus „gespeicherten“ (unkomprimierten)
/// Deflate-Blöcken. Das ist größer als nötig, aber gültig und überall lesbar.
/// Nur `dart:typed_data` und Ganzzahl-Arithmetik: läuft auf VM, Web und Server.
library;

import 'dart:typed_data';

/// Kodiert [pixels] (Zeile für Zeile, `width * height` Grauwerte 0–255).
Uint8List encodeGrayPng(int width, int height, Uint8List pixels) {
  assert(pixels.length == width * height);
  // Jede Zeile beginnt mit dem Filtertyp 0 („keiner“).
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    raw.addByte(0);
    raw.add(Uint8List.sublistView(pixels, y * width, (y + 1) * width));
  }
  final out = BytesBuilder(copy: false)
    ..add(const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // Bittiefe
    ..setUint8(9, 0); // Farbtyp 0 = Graustufen
  _chunk(out, 'IHDR', header.buffer.asUint8List());
  _chunk(out, 'IDAT', _zlibStored(raw.takeBytes()));
  _chunk(out, 'IEND', Uint8List(0));
  return out.takeBytes();
}

void _chunk(BytesBuilder out, String type, Uint8List data) {
  final typeBytes = Uint8List.fromList(type.codeUnits);
  final length = ByteData(4)..setUint32(0, data.length);
  out
    ..add(length.buffer.asUint8List())
    ..add(typeBytes)
    ..add(data);
  final crc = ByteData(4)
    ..setUint32(0, crc32(Uint8List.fromList([...typeBytes, ...data])));
  out.add(crc.buffer.asUint8List());
}

/// zlib-Strom aus unkomprimierten Blöcken zu höchstens 65535 Bytes.
Uint8List _zlibStored(Uint8List data) {
  final out = BytesBuilder(copy: false)..add(const [0x78, 0x01]);
  var offset = 0;
  do {
    final size = data.length - offset < 65535 ? data.length - offset : 65535;
    final last = offset + size >= data.length;
    final head = ByteData(5)
      ..setUint8(0, last ? 1 : 0)
      ..setUint16(1, size, Endian.little)
      ..setUint16(3, size ^ 0xffff, Endian.little);
    out
      ..add(head.buffer.asUint8List())
      ..add(Uint8List.sublistView(data, offset, offset + size));
    offset += size;
  } while (offset < data.length);
  final adler = ByteData(4)..setUint32(0, adler32(data));
  out.add(adler.buffer.asUint8List());
  return out.takeBytes();
}

/// CRC-32 (IEEE) über [data]; Tabelle wird einmal berechnet.
int crc32(Uint8List data) {
  var crc = 0xffffffff;
  for (final byte in data) {
    crc = _crcTable[(crc ^ byte) & 0xff] ^ (crc >> 8);
  }
  return (crc ^ 0xffffffff) & 0xffffffff;
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) == 1 ? 0xedb88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

/// Adler-32 über [data].
int adler32(Uint8List data) {
  var a = 1;
  var b = 0;
  for (final byte in data) {
    a = (a + byte) % 65521;
    b = (b + a) % 65521;
  }
  return (b << 16) | a;
}
