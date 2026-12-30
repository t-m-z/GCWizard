/// Dateitypen an den ersten Bytes erkennen, Archive auflisten und auspacken.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../images/image_file.dart';

typedef FileType = ({String extension, String mime});

/// Anfang der Datei in Hex, `..` steht für ein beliebiges Byte.
/// Quelle: https://en.wikipedia.org/wiki/List_of_file_signatures
const _signatures = <(String, FileType)>[
  ('504B0304', (extension: 'zip', mime: 'application/zip')),
  ('377ABCAF271C', (extension: '7z', mime: 'application/x-7z-compressed')),
  ('526172211A07', (extension: 'rar', mime: 'application/vnd.rar')),
  ('1F8B', (extension: 'gz', mime: 'application/gzip')),
  ('425A68', (extension: 'bz2', mime: 'application/x-bzip2')),
  ('25504446', (extension: 'pdf', mime: 'application/pdf')),
  ('4D546864', (extension: 'mid', mime: 'audio/midi')),
  ('4F676753', (extension: 'ogg', mime: 'audio/ogg')),
  ('664C6143', (extension: 'flac', mime: 'audio/flac')),
  ('52494646........57415645', (extension: 'wav', mime: 'audio/wav')),
  ('52494646........41564920', (extension: 'avi', mime: 'video/x-msvideo')),
  ('494433', (extension: 'mp3', mime: 'audio/mpeg')),
  ('FFFA', (extension: 'mp3', mime: 'audio/mpeg')),
  ('FFFB', (extension: 'mp3', mime: 'audio/mpeg')),
  ('FFF3', (extension: 'mp3', mime: 'audio/mpeg')),
  ('FFF2', (extension: 'mp3', mime: 'audio/mpeg')),
  ('........66747970', (extension: 'mp4', mime: 'video/mp4')),
  ('3026B275', (extension: 'wmv', mime: 'video/x-ms-wmv')),
  ('464F524D........38535658', (extension: 'snd', mime: 'audio/x-8svx')),
  ('4D5A', (extension: 'exe', mime: 'application/octet-stream')),
  ('7F454C46', (extension: 'elf', mime: 'application/octet-stream')),
  ('1B4C7561', (extension: 'luac', mime: 'application/octet-stream')),
  ('020A4341525400', (extension: 'gwc', mime: 'application/octet-stream')),
  ('020B4341525400', (extension: 'gwc', mime: 'application/octet-stream')),
];

const _text = (extension: 'txt', mime: 'text/plain');
const _tar = (extension: 'tar', mime: 'application/x-tar');
const _unknown = (extension: 'bin', mime: 'application/octet-stream');

bool _starts(Uint8List bytes, String signature) {
  if (bytes.length < signature.length ~/ 2) return false;
  for (var i = 0; i < signature.length; i += 2) {
    final byte = int.tryParse(signature.substring(i, i + 2), radix: 16);
    if (byte != null && bytes[i ~/ 2] != byte) return false;
  }
  return true;
}

/// Der Typ von [bytes]. Lesbarer Text ist `txt`, Unbekanntes `bin`.
FileType fileTypeOf(Uint8List bytes) {
  if (imageTypeOf(bytes) case (:final mime, :final extension)) {
    return (extension: extension, mime: mime);
  }
  if (bytes.length > 262 && latin1.decode(bytes.sublist(257, 262)) == 'ustar') {
    return _tar;
  }
  // Text zuerst: „MZ“ oder „BZh“ können auch der Anfang eines Satzes sein.
  if (readableText(bytes) != null && !_starts(bytes, '25504446')) return _text;
  for (final (signature, type) in _signatures) {
    if (_starts(bytes, signature)) return type;
  }
  return _unknown;
}

final _control = RegExp(r'[\x00-\x08\x0E-\x1F\x7F]');

/// [bytes] als UTF-8, wenn das ein Text ohne Steuerzeichen ist.
String? readableText(Uint8List bytes) {
  try {
    final text = utf8.decode(bytes);
    return _control.hasMatch(text) ? null : text;
  } on FormatException {
    return null;
  }
}

/// Namen und Größen der Dateien in einem ZIP- oder TAR-Archiv, sonst `null`.
List<({String name, int size})>? archiveContent(
  Uint8List bytes,
  FileType type,
) {
  try {
    final archive = switch (type.extension) {
      'zip' => ZipDecoder().decodeBytes(bytes),
      'tar' => TarDecoder().decodeBytes(bytes),
      _ => null,
    };
    return archive == null
        ? null
        : [
            for (final file in archive)
              if (file.isFile) (name: file.name, size: file.size),
          ];
  } on Object {
    // Beschädigte Archive lösen verschiedene Fehler aus.
    return null;
  }
}

/// Bricht ab, bevor eine kleine Datei sich zu Gigabytes aufbläht.
final class _LimitedOutput extends OutputMemoryStream {
  _LimitedOutput(this._max);
  final int _max;

  @override
  set length(int value) {
    if (value > _max) throw ArchiveException('too large');
    super.length = value;
  }
}

/// Entpackt zlib-Daten auf höchstens [maxBytes]; `null`, wenn das nicht geht.
Uint8List? inflate(Uint8List bytes, {required int maxBytes}) {
  final output = _LimitedOutput(maxBytes);
  try {
    const ZLibDecoder().decodeStream(InputMemoryStream(bytes), output);
  } on Object {
    return null;
  }
  return Uint8List.fromList(output.getBytes());
}

/// Beim Verstecken schnitt die alte App leere Bytes am Ende ab, und ein ZIP endet
/// fast immer damit. Hier kommen sie wieder dran.
Uint8List _completeZip(Uint8List bytes) {
  for (var at = bytes.length - 4; at >= max(0, bytes.length - 21); at--) {
    if (_starts(Uint8List.sublistView(bytes, at), '504B0506')) {
      return Uint8List(at + 22)..setAll(0, bytes);
    }
  }
  return bytes;
}

/// Packt ein Archiv oder eine gepackte Datei aus, zusammen höchstens [maxBytes].
/// Was sich nicht lesen lässt (Passwort, beschädigt, zu groß), hat keine
/// `bytes`. `null`, wenn der Kern [type] nicht auspacken kann.
List<({String name, int size, Uint8List? bytes})>? unpack(
  Uint8List bytes,
  FileType type, {
  required int maxBytes,
}) {
  var left = maxBytes;
  Uint8List? read(void Function(OutputStream) write) {
    final output = _LimitedOutput(left);
    try {
      write(output);
    } on Object {
      return null; // beschädigte Archive lösen verschiedene Fehler aus
    }
    left -= output.length;
    return Uint8List.fromList(output.getBytes());
  }

  try {
    switch (type.extension) {
      case 'zip' || 'tar':
        final archive = type.extension == 'zip'
            ? ZipDecoder().decodeBytes(_completeZip(bytes))
            : TarDecoder().decodeBytes(bytes);
        return [
          for (final file in archive)
            if (file.isFile)
              (name: file.name, size: file.size, bytes: read(file.decompress)),
        ];
      case 'bz2' || 'gz':
        final input = InputMemoryStream(bytes);
        final content = read(
          (output) => type.extension == 'bz2'
              ? BZip2Decoder().decodeStream(input, output, throwOnError: true)
              : const GZipDecoder().decodeStream(
                  input,
                  output,
                  throwOnError: true,
                ),
        );
        return [(name: '', size: content?.length ?? 0, bytes: content)];
      default:
        return null;
    }
  } on Object {
    return null;
  }
}

/// Ein ZIP-Archiv aus [files], ungepackt, weil Bilder schon gepackt sind.
Uint8List zipFiles(List<({String name, Uint8List bytes})> files) {
  final archive = Archive();
  for (final (:name, :bytes) in files) {
    archive.addFile(ArchiveFile.noCompress(name, bytes.length, bytes));
  }
  return ZipEncoder().encodeBytes(archive);
}
