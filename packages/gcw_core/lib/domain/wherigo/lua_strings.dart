/// Zeichenketten aus dem Lua-Code von Wherigo-Cartridges (ARC-027).
///
/// Lua kennt nur Bytes: Umlaute zählen als zwei, Steuerzeichen stehen als `\001`
/// oder `\n` im Quelltext.
library;

import 'dart:convert';

const _escapes = {
  'a': 7,
  'b': 8,
  't': 9,
  'n': 10,
  'v': 11,
  'f': 12,
  'r': 13,
  '"': 34,
  r'\': 92,
};

/// Bytes zu [source], wie Lua sie liest.
List<int> luaBytes(String source) {
  final bytes = <int>[];
  var end = 0;
  for (final match in RegExp(
    r'\\(\d{1,3}|[^\d])',
    dotAll: true,
  ).allMatches(source)) {
    bytes.addAll(utf8.encode(source.substring(end, match.start)));
    final code = match[1]!;
    final number = int.tryParse(code) ?? _escapes[code];
    if (number != null && number < 256) {
      bytes.add(number);
    } else {
      bytes.addAll(utf8.encode(match[0]!));
    }
    end = match.end;
  }
  return bytes..addAll(utf8.encode(source.substring(end)));
}

/// Schreibt [bytes] als Lua-Quelltext, alles außer ASCII als Zahl.
String luaSource(List<int> bytes) => [
  for (final byte in bytes)
    if (_escapes.entries.where((e) => e.value == byte).firstOrNull
        case final e?)
      '\\${e.key}'
    else if (byte < 32 || byte > 126)
      '\\${'$byte'.padLeft(3, '0')}'
    else
      String.fromCharCode(byte),
].join();

/// Text aus [bytes]: UTF-8, sonst Latin-1.
String bytesToText(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
