/// Exif-Angaben: ein kleines TIFF-Verzeichnis mit Verweisen.
library;

import 'dart:math';
import 'dart:typed_data';

import 'exif_tags.dart';
import 'image_bytes.dart';

/// Eine Angabe: Name und lesbarer Wert.
typedef MetadataEntry = ({String name, String value});

typedef Exif = ({
  /// Verzeichnis (`image`, `exif`, `gps`, `interop`, `thumbnail`) → Angaben.
  Map<String, List<MetadataEntry>> sections,
  ({double latitude, double longitude})? position,
  Uint8List? thumbnail,

  /// XMP-Text aus einer TIFF-Datei.
  Uint8List? xmp,
});

const _exifPointer = 0x8769,
    _gpsPointer = 0x8825,
    _interopPointer = 0xA005,
    _thumbnailStart = 0x0201,
    _thumbnailLength = 0x0202,
    _xmpTag = 0x02BC;

/// Bytes je Wert der Typen 1 bis 13.
const _sizes = [0, 1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8, 4];

/// Ein Wert vor dem Umwandeln in Text.
typedef _Raw = ({int type, int count, int at});

/// Liest [bytes] ab dem TIFF-Kopf. `null`, wenn dort keiner steht.
Exif? readExif(Uint8List bytes) {
  final b = ImageBytes(bytes, little: ImageBytes(bytes).has(0, 'II'));
  if (!b.has(0, 'II*\x00') && !b.has(0, 'MM\x00*')) return null;
  final sections = <String, List<MetadataEntry>>{};
  final directories = <String, Map<int, _Raw>>{};
  final seen = <int>{};

  int? read(String section, int at) {
    if (!seen.add(at)) return null;
    final Map<int, _Raw> found;
    final int next;
    try {
      (found, next) = _directory(b, at);
    } on FormatException {
      return null;
    }
    directories[section] = found;
    final names = switch (section) {
      'gps' => gpsTagNames,
      'interop' => interopTagNames,
      _ => exifTagNames,
    };
    final entries = <MetadataEntry>[];
    for (final MapEntry(key: tag, value: raw) in found.entries) {
      if (const {_exifPointer, _gpsPointer, _interopPointer}.contains(tag) ||
          tag == _xmpTag && section == 'image') {
        continue;
      }
      try {
        final value = _value(b, tag, raw, names);
        if (value.trim().isEmpty) continue;
        final number = tag.toRadixString(16).toUpperCase().padLeft(4, '0');
        entries.add((name: names[tag] ?? 'Tag 0x$number', value: value));
      } on FormatException {
        continue; // Verweis hinter das Ende der Datei
      }
    }
    if (entries.isNotEmpty) sections[section] = entries;
    return next;
  }

  void follow(String from, int tag, String section) {
    if (directories[from]?[tag] case final raw?) {
      if (_integer(b, raw) case final at?) read(section, at);
    }
  }

  final int first;
  try {
    first = b.number(4, 4);
  } on FormatException {
    return null;
  }
  final next = read('image', first);
  follow('image', _exifPointer, 'exif');
  follow('image', _gpsPointer, 'gps');
  follow('exif', _interopPointer, 'interop');
  if (next != null && next > 0) read('thumbnail', next);

  Uint8List? thumbnail;
  if (directories['thumbnail'] case final entries?) {
    final at = _integer(b, entries[_thumbnailStart]);
    final length = _integer(b, entries[_thumbnailLength]);
    if (at != null && length != null && length > 4 && at + length <= b.length) {
      thumbnail = Uint8List.fromList(b.part(at, at + length));
    }
  }
  Uint8List? xmp;
  if (directories['image']?[_xmpTag] case final raw?) {
    try {
      xmp = b.part(raw.at, raw.at + raw.count * _sizes[raw.type]);
    } on FormatException {
      xmp = null;
    }
  }
  return (
    sections: sections,
    position: _position(b, directories['gps']),
    thumbnail: thumbnail,
    xmp: xmp,
  );
}

(Map<int, _Raw>, int) _directory(ImageBytes b, int at) {
  final count = b.number(at, 2);
  final entries = <int, _Raw>{};
  for (var i = 0; i < count; i++) {
    final from = at + 2 + i * 12;
    if (from + 12 > b.length) break;
    final type = b.number(from + 2, 2), values = b.number(from + 4, 4);
    if (type == 0 || type >= _sizes.length) continue;
    entries[b.number(from, 2)] = (
      type: type,
      count: values,
      at: values * _sizes[type] <= 4 ? from + 8 : b.number(from + 8, 4),
    );
  }
  final end = at + 2 + count * 12;
  return (entries, end + 4 <= b.length ? b.number(end, 4) : 0);
}

int? _integer(ImageBytes b, _Raw? raw) {
  if (raw == null || raw.count < 1 || !const {3, 4, 13}.contains(raw.type)) {
    return null;
  }
  return b.number(raw.at, _sizes[raw.type]);
}

/// Mehr Werte zeigt eine Angabe nicht.
const _shownValues = 32;

String _value(ImageBytes b, int tag, _Raw raw, Map<int, String> names) {
  final standard = names == exifTagNames;
  final (:type, :count, :at) = raw;
  final size = _sizes[type];
  // Prüft auch, ob die Werte ganz in der Datei liegen.
  final bytes = b.part(at, at + count * size);
  if (standard) {
    if (tag == 0x927C) return '$count Bytes'; // MakerNote
    if (tag >= 0x9C9B && tag <= 0x9C9F) return _utf16(bytes, little: true);
  }
  if (const {
    'UserComment',
    'GPSProcessingMethod',
    'GPSAreaInformation',
  }.contains(names[tag])) {
    return _comment(b, bytes);
  }
  if (type == 2) return textOf(bytes);
  final meanings = standard ? exifMeanings[tag] : null;
  if (type == 1 || type == 6 || type == 7) {
    if (meanings != null) {
      return [
        for (final v in bytes)
          if (v != 0 || count == 1) meanings[v] ?? '$v',
      ].join(' ');
    }
    final text = textOf(bytes);
    if (text.isNotEmpty && !_unreadable.hasMatch(text)) return text;
    if (count == 1) return '${bytes[0]}';
    final shown = bytes
        .take(_shownValues)
        .map((v) => v.toRadixString(16).padLeft(2, '0').toUpperCase());
    return _cut(shown.join(' '), count);
  }
  final values = [
    for (var i = 0; i < min(count, _shownValues); i++)
      _number(b, type, at + i * size),
  ];
  if (count == 1 && meanings?[int.tryParse(values[0])] != null) {
    return '${values[0]} (${meanings![int.parse(values[0])]})';
  }
  return _cut(values.join(', '), count);
}

final _unreadable = RegExp(r'[\x00-\x08\x0E-\x1F\x7F-\x9F]');

String _cut(String text, int count) =>
    count > _shownValues ? '$text … ($count)' : text;

String _number(ImageBytes b, int type, int at) {
  int signed(int value, int bits) =>
      value >= pow(2, bits - 1) ? value - pow(2, bits).toInt() : value;
  switch (type) {
    case 5 || 10:
      final (top, bottom) = _fraction(b, type, at);
      final divisor = max(1, top.gcd(bottom));
      final short = '${top ~/ divisor}/${bottom ~/ divisor}';
      if (bottom == 0) return '$top/0';
      if (bottom ~/ divisor == 1) return '${top ~/ divisor}';
      final decimal = (top / bottom)
          .toStringAsPrecision(6)
          .replaceFirst(RegExp(r'\.?0+$'), '');
      return '$short ($decimal)';
    case 8:
      return '${signed(b.number(at, 2), 16)}';
    case 9:
      return '${signed(b.number(at, 4), 32)}';
    case 11 || 12:
      final size = _sizes[type];
      final view = ByteData.sublistView(b.part(at, at + size));
      final endian = b.little ? Endian.little : Endian.big;
      return '${type == 11 ? view.getFloat32(0, endian) : view.getFloat64(0, endian)}';
    default:
      return '${b.number(at, _sizes[type])}';
  }
}

(int, int) _fraction(ImageBytes b, int type, int at) {
  var top = b.number(at, 4), bottom = b.number(at + 4, 4);
  if (type == 10) {
    if (top >= 0x80000000) top -= 0x100000000;
    if (bottom >= 0x80000000) bottom -= 0x100000000;
    if (bottom < 0) (top, bottom) = (-top, -bottom);
  }
  return (top, bottom);
}

/// Kommentar mit vorangestelltem Zeichensatz.
String _comment(ImageBytes b, Uint8List bytes) {
  final c = ImageBytes(bytes);
  if (bytes.length < 8) return textOf(bytes).trim();
  final text = Uint8List.sublistView(bytes, 8);
  if (c.has(0, 'UNICODE\x00')) return _utf16(text, little: b.little).trim();
  if (c.has(0, 'ASCII\x00') ||
      c.has(0, 'JIS\x00') ||
      bytes.take(8).every((v) => v == 0)) {
    return textOf(text).trim();
  }
  return textOf(bytes).trim();
}

String _utf16(Uint8List bytes, {required bool little}) {
  final units = [
    for (var i = 0; i + 1 < bytes.length; i += 2)
      little ? bytes[i] | bytes[i + 1] << 8 : bytes[i] << 8 | bytes[i + 1],
  ];
  while (units.isNotEmpty && units.last == 0) {
    units.removeLast();
  }
  return String.fromCharCodes(units);
}

({double latitude, double longitude})? _position(
  ImageBytes b,
  Map<int, _Raw>? gps,
) {
  double? read(int tag, String negative, String positive) {
    final sign = gps?[tag], value = gps?[tag + 1];
    if (sign == null || value == null || value.count < 1) return null;
    if (value.type != 5 && value.type != 10) return null;
    final letter = textOf(
      b.part(sign.at, sign.at + sign.count * _sizes[sign.type]),
    ).trim().toUpperCase();
    if (!letter.startsWith(negative) && !letter.startsWith(positive)) {
      return null;
    }
    var result = 0.0, factor = 1.0;
    for (var i = 0; i < min(3, value.count); i++) {
      final (top, bottom) = _fraction(b, value.type, value.at + i * 8);
      // Manche Kameras schreiben 0/0 für fehlende Sekunden.
      if (bottom == 0 && i == 0) return null;
      if (bottom != 0) result += top / bottom / factor;
      factor *= 60;
    }
    return letter.startsWith(negative) ? -result : result;
  }

  try {
    return position(read(1, 'S', 'N'), read(3, 'W', 'E'));
  } on FormatException {
    return null;
  }
}

/// Eine gültige Position. 0/0 schreiben Kameras ohne Empfang.
({double latitude, double longitude})? position(
  double? latitude,
  double? longitude,
) =>
    latitude == null ||
        longitude == null ||
        latitude.abs() > 90 ||
        longitude.abs() > 180 ||
        latitude == 0 && longitude == 0
    ? null
    : (latitude: latitude, longitude: longitude);
