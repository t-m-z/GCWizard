/// Bytes aus Hexadezimal- oder Binärziffern lesen.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../src/result.dart';

Err<Uint8List> _error(String code, [Map<String, Object?> more = const {}]) =>
    Err(
      AppException(
        'error_hexstring2file_$code',
        fields: {'field': 'input', ...more},
      ),
    );

/// Nur 0, 1 und Leerraum gelten bei [digits] `auto` als Binärzahlen.
Result<Uint8List> parseBytes(String input, String digits) =>
    digits == 'binary' ||
        digits == 'auto' && !RegExp(r'[^01\s]').hasMatch(input)
    ? _parseBinary(input)
    : _parseHex(input);

Result<Uint8List> _parseBinary(String input) {
  final wrong = RegExp(r'[2-9A-Za-z]').firstMatch(input);
  if (wrong != null) return _error('sign', {'sign': wrong[0]});
  final bits = input.replaceAll(RegExp('[^01]'), '');
  if (bits.length % 8 != 0) return _error('bits', {'count': bits.length});
  return Ok(
    Uint8List.fromList([
      for (var i = 0; i < bits.length; i += 8)
        int.parse(bits.substring(i, i + 8), radix: 2),
    ]),
  );
}

Result<Uint8List> _parseHex(String input) {
  // Übliche Schreibweisen in Quelltexten: 0x50, \x50, 50h.
  final text = input
      .replaceAll(RegExp(r'(?:\b0|\\)x', caseSensitive: false), ' ')
      .replaceAllMapped(
        RegExp(r'\b([0-9A-F]{2})h\b', caseSensitive: false),
        (match) => match[1]!,
      );
  final wrong = RegExp('[G-Zg-z]').firstMatch(text);
  if (wrong != null) return _error('sign', {'sign': wrong[0]});
  final parts = [
    for (final match in RegExp('[0-9A-Fa-f]+').allMatches(text)) match[0]!,
  ];
  // Einzeln geschriebene Bytes wie „50 4B 3 4“ behalten ihre Grenzen.
  final separate =
      parts.isNotEmpty && parts.map((part) => part.length).reduce(max) == 2;
  final hex = [for (final part in parts) separate ? part.padLeft(2, '0') : part]
      .join();
  if (hex.length.isOdd) return _error('odd', {'count': hex.length});
  return Ok(
    Uint8List.fromList([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]),
  );
}
