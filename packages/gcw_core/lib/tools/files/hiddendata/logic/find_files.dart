/// Sucht Dateien in einer Datei: in Archiven, angehängt oder mittendrin.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../../domain/files/file_length.dart';
import '../../../../domain/files/file_type.dart';
import '../../../../domain/images/image_file.dart';
import '../../../../src/files.dart';
import '../../../../src/result.dart';
import '../../../../src/run_contract.dart';

/// Ein Fund. [path] nennt auch die Dateien, in denen er steckt. [bytes] fehlt,
/// wenn ein Archiv die Datei nicht hergibt, z. B. wegen eines Passworts.
typedef FoundFile = ({String path, FileType type, int size, Uint8List? bytes});

/// Mehr Funde nennt das Tool nicht.
const maxFound = 100;
const _maxDepth = 8;
const _maxUnpacked = 104857600;

const _unreadable = (
  extension: 'hiddendata.unreadable',
  mime: 'application/octet-stream',
);
const _archives = {'zip', 'rar', '7z', 'tar', 'gz', 'bz2'};

/// Der Text in [bytes], auch in Latin-1: So hängte die alte App Umlaute an, und
/// ältere Textdateien sind oft so gespeichert.
String? textIn(Uint8List bytes) =>
    readableText(bytes) ??
    (bytes.every(
          (b) => b >= 0x20 && b < 0x7F || b >= 0xA0 || b >= 0x09 && b <= 0x0D,
        )
        ? latin1.decode(bytes)
        : null);

FileType _typeOf(Uint8List bytes) {
  final type = fileTypeOf(bytes);
  return type.extension == 'bin' && textIn(bytes) != null
      ? (extension: 'txt', mime: 'text/plain')
      : type;
}

Future<List<FoundFile>> findFiles(FileValue file, RunContext ctx) async {
  final search = _Search(ctx);
  await search.scan(file.bytes, file.name, '', 0);
  return search.found;
}

final class _Search {
  _Search(this.ctx);

  final RunContext ctx;
  final found = <FoundFile>[];
  int _unpacked = 0, _number = 0;

  /// Sucht in [bytes]; [folder] ist der Weg dorthin, leer oder mit `/` am Ende.
  Future<void> scan(
    Uint8List bytes,
    String name,
    String folder,
    int depth,
  ) async {
    await ctx.checkpoint();
    if (depth > _maxDepth || found.length >= maxFound) return;
    final type = _typeOf(bytes);
    var at = fileLength(bytes) ?? bytes.length;
    final first = Uint8List.sublistView(bytes, 0, at);
    if (_archives.contains(type.extension)) {
      await _unpack(first, type, name, folder, depth);
    }
    // Angehängtes. Leere Bytes am Ende füllen nur auf.
    while (at < bytes.length) {
      final rest = Uint8List.sublistView(bytes, at);
      if (rest.every((byte) => byte == 0)) break;
      final length = fileLength(rest) ?? rest.length;
      await _add(Uint8List.sublistView(rest, 0, length), folder, depth);
      at += length;
    }
    // In Archiven ist alles gefunden, was darin steckt, und in einem Text kann
    // keine Datei stecken.
    if (!_archives.contains(type.extension) && type.extension != 'txt') {
      await _searchInside(first, type.extension == 'mp3', folder, depth);
    }
  }

  Future<void> _unpack(
    Uint8List bytes,
    FileType type,
    String name,
    String folder,
    int depth,
  ) async {
    final files = unpack(bytes, type, maxBytes: _maxUnpacked - _unpacked);
    for (final file in files ?? const <Never>[]) {
      if (found.length >= maxFound) return;
      final content = file.bytes;
      final inner = file.name.isEmpty ? _withoutEnding(name) : file.name;
      final path = '$folder$inner';
      _unpacked += content?.length ?? 0;
      found.add((
        path: path,
        type: content == null ? _unreadable : _typeOf(content),
        size: file.size,
        bytes: content,
      ));
      if (content != null) await scan(content, inner, '$path/', depth + 1);
    }
  }

  /// Eine Tonaufnahme ([sound]) besteht aus lauter Blöcken, die für sich wieder
  /// eine wären.
  Future<void> _searchInside(
    Uint8List bytes,
    bool sound,
    String folder,
    int depth,
  ) async {
    var next = 1, tries = 0;
    for (final start in possibleStarts(bytes, 1)) {
      if (start < next) continue;
      if (sound && bytes[start] == 0xFF && bytes[start + 1] != 0xD8) continue;
      if (found.length >= maxFound) return;
      if (++tries % 1000 == 0) await ctx.checkpoint();
      final rest = Uint8List.sublistView(bytes, start);
      final length = fileLength(rest);
      if (length == null) continue;
      final file = Uint8List.sublistView(rest, 0, length);
      if (!_isWhole(file)) continue;
      await _add(file, folder, depth);
      next = start + length;
    }
  }

  /// Ein Bild muss sich auch lesen lassen. Sonst passen nur zufällig ein paar
  /// Bytes.
  static bool _isWhole(Uint8List bytes) =>
      imageTypeOf(bytes) == null || readImage(FileValue('', bytes)) is Ok;

  Future<void> _add(Uint8List bytes, String folder, int depth) async {
    if (found.length >= maxFound) return;
    final type = _typeOf(bytes);
    final name = 'hidden_${++_number}.${type.extension}';
    found.add((
      path: '$folder$name',
      type: type,
      size: bytes.length,
      bytes: Uint8List.fromList(bytes),
    ));
    await scan(bytes, name, '$folder$name/', depth + 1);
  }

  /// `a.tar.gz` enthält `a.tar`.
  static String _withoutEnding(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}
