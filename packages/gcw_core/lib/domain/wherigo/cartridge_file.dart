/// Liest Wherigo-Cartridges im Format GWC (Version 2.10 und 2.11).
///
/// Der Aufbau folgt https://github.com/driquet/gwcd und dem WF.Compiler
/// (https://github.com/WFoundation/WF.Compiler): Kennung, Verzeichnis der
/// Objekte, Kopf, dann die Objekte. Objekt 0 ist der übersetzte Lua-Code, die
/// übrigen sind Bilder, Töne und Texte. Alle Zahlen beginnen mit dem
/// niedrigsten Byte, Texte enden mit einem Null-Byte.
library;

import 'dart:typed_data';

import 'lua_strings.dart';

/// Dateiendungen zu den Arten von Objekten.
const cartridgeMediaTypes = {
  1: 'bmp',
  2: 'png',
  3: 'jpg',
  4: 'gif',
  17: 'wav',
  18: 'mp3',
  19: 'fdl',
  20: 'snd',
  21: 'ogg',
  33: 'swf',
  49: 'txt',
};

/// Ein Objekt: seine Bytes stehen ab [offset] in der Datei. Bei gelöschten
/// Objekten und solchen, die über das Ende der Datei reichen, ist [length] 0.
typedef CartridgeObject = ({int id, int type, int offset, int length});

final class CartridgeFile {
  CartridgeFile._({
    required this.version,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.created,
    required this.splashScreen,
    required this.icon,
    required this.type,
    required this.player,
    required this.playerId,
    required this.name,
    required this.guid,
    required this.description,
    required this.startDescription,
    required this.cartridgeVersion,
    required this.author,
    required this.company,
    required this.device,
    required this.completionCode,
    required this.objects,
  });

  /// Version des Dateiformats, z. B. `2.11`.
  final String version;

  final double latitude;
  final double longitude;
  final double altitude;

  /// Zeitpunkt der Übersetzung. Eine Zeitzone steht nicht in der Datei.
  final DateTime created;

  /// Nummern der Objekte mit Titelbild und Symbol, `null` ohne Bild.
  final int? splashScreen;
  final int? icon;

  final String type;
  final String player;
  final int playerId;
  final String name;
  final String guid;
  final String description;
  final String startDescription;
  final String cartridgeVersion;
  final String author;
  final String company;
  final String device;
  final String completionCode;

  /// Der Lua-Code zuerst, dann die Medien.
  final List<CartridgeObject> objects;

  /// Wirft eine [FormatException], wenn [bytes] keine Cartridge sind oder der
  /// Kopf unvollständig ist.
  factory CartridgeFile.read(Uint8List bytes) {
    if (!isCartridge(bytes)) throw const FormatException('No cartridge');
    final reader = _Reader(bytes)..position = 7;
    final directory = [
      for (var i = reader.short(); i > 0; i--)
        (id: reader.short(), address: reader.int32()),
    ];
    reader.int32(); // Länge des Kopfs
    final latitude = reader.float64();
    final longitude = reader.float64();
    final altitude = reader.float64();
    final created = reader.int64();
    int? picture() => switch (reader.short()) {
      0 || >= 0x8000 => null,
      final id => id,
    };
    final splashScreen = picture();
    final icon = picture();
    final type = reader.text();
    final player = reader.text();
    final playerId = reader.int64();
    final name = reader.text();
    final guid = reader.text();
    final description = reader.text();
    final startDescription = reader.text();
    final cartridgeVersion = reader.text();
    final author = reader.text();
    final company = reader.text();
    final device = reader.text();
    reader.int32(); // Länge des Codes mit dem Null-Byte
    final completionCode = reader.text();
    return CartridgeFile._(
      version: '${bytes[0]}.${bytes[1]}',
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      created: DateTime.utc(2004, 2, 10, 1).add(Duration(seconds: created)),
      splashScreen: splashScreen,
      icon: icon,
      type: type,
      player: player,
      playerId: playerId,
      name: name,
      guid: guid,
      description: description,
      startDescription: startDescription,
      cartridgeVersion: cartridgeVersion,
      author: author,
      company: company,
      device: device,
      completionCode: completionCode,
      objects: [
        for (final (i, entry) in directory.indexed)
          reader.object(entry.id, entry.address, isCode: i == 0),
      ],
    );
  }

  /// Ob [bytes] mit der Kennung einer Cartridge beginnen.
  static bool isCartridge(Uint8List bytes) =>
      bytes.length > 9 &&
      bytes[0] == 2 &&
      (bytes[1] == 10 || bytes[1] == 11) &&
      String.fromCharCodes(bytes, 2, 7) == 'CART\x00';
}

/// Eine fertige Web-App prüft Listengrenzen womöglich nicht, deshalb prüft
/// [_take] das Ende selbst.
final class _Reader {
  _Reader(this.bytes) : _data = ByteData.sublistView(bytes);

  final Uint8List bytes;
  final ByteData _data;
  int position = 0;

  int _take(int count) {
    if (position < 0 || count > bytes.length - position) {
      throw const FormatException('Cartridge ends too early');
    }
    final start = position;
    position += count;
    return start;
  }

  int short() => _data.getUint16(_take(2), Endian.little);

  int int32() => _data.getInt32(_take(4), Endian.little);

  /// Ohne `getInt64`, das es im Browser nicht gibt.
  int int64() {
    final low = _data.getUint32(_take(4), Endian.little);
    return int32() * 0x100000000 + low;
  }

  double float64() => _data.getFloat64(_take(8), Endian.little);

  String text() {
    final start = position;
    final end = bytes.indexOf(0, start);
    if (end < 0) throw const FormatException('Cartridge ends too early');
    position = end + 1;
    return bytesToText(bytes.sublist(start, end));
  }

  CartridgeObject object(int id, int address, {required bool isCode}) {
    try {
      position = address;
      var type = 0;
      if (!isCode) {
        if (bytes[_take(1)] == 0) {
          return (id: id, type: 0, offset: address, length: 0);
        }
        type = int32();
      }
      final length = int32();
      if (length < 0) throw const FormatException('Negative length');
      return (id: id, type: type, offset: _take(length), length: length);
    } on FormatException {
      return (id: id, type: 0, offset: address, length: 0);
    }
  }
}
