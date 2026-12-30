// Baut eine kleine Wherigo-Cartridge (GWC) für Tests.
import 'dart:convert';
import 'dart:typed_data';

/// 1 × 1 Bildpunkt, PNG.
final pngDot = base64.decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Anfang einer WAV-Datei; mehr liest niemand.
final wavStart = ascii.encode('RIFF\x04\x00\x00\x00WAVEfmt ');

/// Eine Cartridge mit [lua] (übersetzter Lua-Code) und [media]: Typ in der
/// Cartridge und Bytes, `null` für ein Medium ohne Datei. Titelbild ist das
/// erste Medium.
Uint8List cartridge(
  List<int> lua, {
  List<(int, List<int>)?> media = const [],
  double latitude = 50.5,
  double longitude = 8.25,
  int playerId = 1,
}) {
  final head = _Bytes()
    ..float(latitude)
    ..float(longitude)
    ..float(100)
    ..long(1000)
    ..short(media.isEmpty ? 0xFFFF : 1)
    ..short(0xFFFF)
    ..text('Geocache')
    ..text('Spielerin')
    ..long(playerId)
    ..text('Testspiel')
    ..text('guid-1')
    ..text('Erste Zeile<BR>\nZweite Zeile')
    ..text('Am Tor')
    ..text('1.2')
    ..text('Autorin')
    ..text('')
    ..text('Windows PPC')
    ..int32(16)
    ..text('ABCDEFGHIJKLMNOP');
  final header = head.bytes;
  final count = media.length + 1;
  final start = 7 + 2 + count * 6 + 4 + header.length;
  final body = _Bytes();
  final offsets = <int>[start];
  body
    ..int32(lua.length)
    ..add(lua);
  for (final medium in media) {
    offsets.add(start + body.length);
    if (medium == null) {
      body.add([0]);
    } else {
      body
        ..add([1])
        ..int32(medium.$1)
        ..int32(medium.$2.length)
        ..add(medium.$2);
    }
  }
  final all = _Bytes()
    ..add([2, 11, 67, 65, 82, 84, 0])
    ..short(count);
  for (final (i, offset) in offsets.indexed) {
    all
      ..short(i)
      ..int32(offset);
  }
  return (all
        ..int32(header.length)
        ..add(header)
        ..add(body.bytes))
      .bytes;
}

final class _Bytes {
  final _builder = BytesBuilder();

  Uint8List get bytes => _builder.toBytes();
  int get length => _builder.length;

  void add(List<int> bytes) => _builder.add(bytes);
  void short(int value) => add([value & 0xFF, value >> 8 & 0xFF]);
  void int32(int value) {
    short(value);
    short(value >> 16);
  }

  void long(int value) {
    int32(value);
    int32(value < 0 ? -1 : 0);
  }

  void float(double value) => add(
    (ByteData(8)..setFloat64(0, value, Endian.little)).buffer.asUint8List(),
  );
  void text(String value) {
    add(utf8.encode(value));
    add([0]);
  }
}
