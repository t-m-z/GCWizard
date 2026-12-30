/// Alles, was eine Bilddatei außer dem Bild enthält: Kommentare, Exif, XMP und
/// Farbprofil.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../files/file_type.dart';
import 'exif.dart';
import 'image_bytes.dart';
import 'xmp.dart';

final class ImageMetadata {
  /// Kommentare und Texte: Name (bei JPEG und GIF leer) und Text.
  final comments = <MetadataEntry>[];

  /// Weitere Angaben des Dateiformats.
  final format = <MetadataEntry>[];

  Exif? exif;
  List<MetadataEntry> xmp = const [];

  /// Name des Farbprofils.
  String? profile;
}

/// Gepackte Texte werden höchstens so groß.
const _textLimit = 4000000;

ImageMetadata readImageMetadata(Uint8List bytes) {
  final b = ImageBytes(bytes);
  final result = ImageMetadata();
  try {
    if (b.has(0, '\xFF\xD8')) {
      _jpeg(b, result);
    } else if (b.has(1, 'PNG')) {
      _png(b, result);
    } else if (b.has(0, 'GIF8')) {
      _gif(b, result);
    } else if (b.has(0, 'RIFF') && b.has(8, 'WEBP')) {
      _webp(b, result);
    } else {
      result.exif = readExif(bytes);
    }
  } on FormatException {
    // Beschädigt: Es gilt, was bis dahin zu lesen war.
  }
  if (result.xmp.isEmpty) {
    final text = result.exif?.xmp ?? _findXmp(b);
    if (text != null && text.length <= xmpLimit) {
      result.xmp = readXmp(textOf(text));
    }
  }
  return result;
}

void _jpeg(ImageBytes b, ImageMetadata result) {
  final profile = BytesBuilder();
  var at = 2;
  while (b.number(at, 1) == 0xFF) {
    final marker = b.number(at + 1, 1);
    if (marker == 0xFF) {
      at++; // Füllbyte
      continue;
    }
    if (marker == 0xD9 || marker == 0xDA) break; // Ende oder Bilddaten
    if (marker == 0x01 || marker >= 0xD0 && marker <= 0xD8) {
      at += 2;
      continue;
    }
    final from = at + 4, end = at + 2 + b.number(at + 2, 2);
    if (end < from) break;
    switch (marker) {
      case 0xE0 when b.has(from, 'JFIF\x00'):
        result.format.add((
          name: 'JFIF Version',
          value:
              '${b.number(from + 5, 1)}.'
              '${b.number(from + 6, 1).toString().padLeft(2, '0')}',
        ));
      case 0xE1 when b.has(from, 'Exif\x00\x00'):
        result.exif ??= readExif(b.part(from + 6, end));
      case 0xE2 when b.has(from, 'ICC_PROFILE\x00'):
        profile.add(b.part(from + 14, end));
      case 0xEE when b.has(from, 'Adobe') && end - from >= 12:
        for (final (name, offset, size) in const [
          ('Adobe Version', 5, 2),
          ('Adobe Flags 0', 7, 2),
          ('Adobe Flags 1', 9, 2),
          ('Adobe TransformCode', 11, 1),
        ]) {
          result.format.add((
            name: name,
            value: '${b.number(from + offset, size)}',
          ));
        }
      case 0xFE:
        _comment(result, '', textOf(b.part(from, end)));
    }
    at = end;
  }
  result.profile = _profileName(profile.takeBytes());
}

void _png(ImageBytes b, ImageMetadata result) {
  var at = 8;
  while (at + 8 <= b.length) {
    final from = at + 8, end = from + b.number(at, 4);
    final type = String.fromCharCodes(b.part(at + 4, from));
    final content = b.part(from, end);
    switch (type) {
      case 'tEXt' || 'zTXt' || 'iTXt' || 'iCCP':
        final zero = b.zero(from, end);
        final name = latin1.decode(b.part(from, zero));
        if (type == 'iCCP') {
          result.profile = name;
          break;
        }
        final Uint8List? text;
        if (type == 'tEXt') {
          text = b.part(zero < end ? zero + 1 : end, end);
        } else if (type == 'zTXt') {
          text = zero + 2 <= end
              ? inflate(b.part(zero + 2, end), maxBytes: _textLimit)
              : null;
        } else {
          final packed = b.number(zero + 1, 1) == 1;
          final language = b.zero(zero + 3, end);
          final translated = b.zero(language + 1, end);
          final rest = b.part(translated + 1, end);
          text = packed ? inflate(rest, maxBytes: _textLimit) : rest;
        }
        if (text == null) break;
        if (name == 'XML:com.adobe.xmp') {
          if (text.length <= xmpLimit) result.xmp = readXmp(textOf(text));
        } else {
          _comment(result, name, textOf(text));
        }
      case 'eXIf':
        result.exif = readExif(content);
      case 'tIME' when content.length == 7:
        String two(int i) => '${content[i]}'.padLeft(2, '0');
        result.format.add((
          name: 'tIME',
          value:
              '${content[0] * 256 + content[1]}-${two(2)}-${two(3)} '
              '${two(4)}:${two(5)}:${two(6)}',
        ));
      case 'IEND':
        return;
    }
    at = end + 4;
  }
}

void _gif(ImageBytes b, ImageMetadata result) {
  result.format.add((
    name: 'GIF Version',
    value: String.fromCharCodes(b.part(3, 6)),
  ));
  int table(int flags) => flags & 0x80 == 0 ? 0 : 3 << (flags & 7) + 1;
  var at = 13 + table(b.number(10, 1));

  /// Inhalt der Teilblöcke ab [at]; danach steht [at] dahinter.
  Uint8List blocks({bool keep = false}) {
    final content = BytesBuilder();
    while (true) {
      final size = b.number(at, 1);
      if (size == 0) break;
      if (keep) content.add(b.part(at + 1, at + 1 + size));
      at += 1 + size;
    }
    at++;
    return content.takeBytes();
  }

  while (true) {
    switch (b.number(at, 1)) {
      case 0x21:
        final comment = b.number(at + 1, 1) == 0xFE;
        at += 2;
        final content = blocks(keep: comment);
        if (comment) _comment(result, '', textOf(content));
      case 0x2C:
        at += 11 + table(b.number(at + 9, 1));
        blocks();
      default:
        return;
    }
  }
}

void _webp(ImageBytes b, ImageMetadata result) {
  final sizes = ImageBytes(b.data, little: true);
  var at = 12;
  while (at + 8 <= b.length) {
    final from = at + 8, end = from + sizes.number(at + 4, 4);
    final content = b.part(from, end);
    if (b.has(at, 'EXIF')) {
      result.exif = readExif(
        b.has(from, 'Exif\x00\x00') ? b.part(from + 6, end) : content,
      );
    } else if (b.has(at, 'XMP ') && content.length <= xmpLimit) {
      result.xmp = readXmp(textOf(content));
    } else if (b.has(at, 'ICCP')) {
      result.profile = _profileName(content);
    }
    at = end + (end.isOdd ? 1 : 0);
  }
}

void _comment(ImageMetadata result, String name, String text) {
  if (text.trim().isNotEmpty) result.comments.add((name: name, value: text));
}

/// XMP steht in jeder Datei ungepackt zwischen denselben Marken.
Uint8List? _findXmp(ImageBytes b) {
  const start = '<x:xmpmeta', end = '</x:xmpmeta>';
  for (var from = 0; from < b.length; from++) {
    if (b.data[from] != 0x3C || !b.has(from, start)) continue;
    for (var to = from; to < b.length; to++) {
      if (b.data[to] == 0x3C && b.has(to, end)) {
        return b.part(from, to + end.length);
      }
    }
    return null;
  }
  return null;
}

/// Name aus der Tabelle `desc` eines ICC-Profils.
String? _profileName(Uint8List bytes) {
  if (bytes.isEmpty) return null;
  final b = ImageBytes(bytes);
  try {
    final count = b.number(128, 4);
    for (var i = 0; i < count && i < 100; i++) {
      final at = 132 + i * 12;
      if (!b.has(at, 'desc')) continue;
      final from = b.number(at + 4, 4);
      if (b.has(from, 'desc')) {
        return textOf(b.part(from + 12, from + 12 + b.number(from + 8, 4)));
      }
      if (b.has(from, 'mluc')) {
        final length = b.number(from + 20, 4),
            text = from + b.number(from + 24, 4);
        return String.fromCharCodes([
          for (var j = 0; j + 1 < length; j += 2) b.number(text + j, 2),
        ]);
      }
    }
  } on FormatException {
    return null;
  }
  return null;
}
