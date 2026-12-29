/// Bytes als Text lesen und schreiben: Text, hexadezimal, binär, dezimal.
library;

import 'dart:typed_data';

enum ByteFormat { text, hex, binary, decimal }

/// Erkennt das Format von [input]: nur 0 und 1 ist binär, nur Ziffern und A bis
/// F hexadezimal, alles andere Text.
ByteFormat guessByteFormat(String input) {
  final compact = input.replaceAll(RegExp(r'\s'), '');
  if (RegExp(r'^[01]+$').hasMatch(compact)) return ByteFormat.binary;
  if (RegExp(r'^[0-9A-Fa-f]+$').hasMatch(compact)) return ByteFormat.hex;
  return ByteFormat.text;
}

/// Liest [input]. `null`, wenn es nicht zu [format] passt. Text darf nur Zeichen
/// bis 255 enthalten (Latin-1); Gruppen ohne Leerzeichen werden zu ganzen Bytes
/// geteilt.
Uint8List? parseBytes(String input, ByteFormat format) {
  final bytes = <int>[];
  if (format == ByteFormat.text) {
    bytes.addAll(input.codeUnits);
  } else {
    final (length, radix) = switch (format) {
      ByteFormat.hex => (2, 16),
      ByteFormat.binary => (8, 2),
      _ => (null, 10),
    };
    for (final group in input.trim().split(RegExp(r'\s+'))) {
      if (group.contains(RegExp('[^0-9A-Fa-f]'))) return null;
      final step = length ?? group.length;
      for (var i = 0; i < group.length; i += step) {
        final end = i + step < group.length ? i + step : group.length;
        final byte = int.tryParse(group.substring(i, end), radix: radix);
        if (byte == null) return null;
        bytes.add(byte);
      }
    }
  }
  if (bytes.isEmpty || bytes.any((byte) => byte > 0xFF)) return null;
  return Uint8List.fromList(bytes);
}

/// Schreibt [bytes]. Als Text werden Steuerzeichen zu Punkten.
String formatBytes(List<int> bytes, ByteFormat format) => switch (format) {
  ByteFormat.text => [
    for (final byte in bytes)
      byte < 32 || (byte > 126 && byte < 161) ? '.' : String.fromCharCode(byte),
  ].join(),
  ByteFormat.hex => [
    for (final byte in bytes)
      byte.toRadixString(16).toUpperCase().padLeft(2, '0'),
  ].join(' '),
  ByteFormat.binary => [
    for (final byte in bytes) byte.toRadixString(2).padLeft(8, '0'),
  ].join(' '),
  ByteFormat.decimal => bytes.join(' '),
};
