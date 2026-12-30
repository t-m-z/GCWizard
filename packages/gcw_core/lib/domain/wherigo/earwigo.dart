/// Die beiden Verfahren, mit denen Earwigo Texte verschleiert (ARC-027).
///
/// Jedes Zeichen der Palette rückt um 9 bis 16 Stellen weiter, je nach seiner
/// Stelle im Text.
library;

import 'dart:convert';

import 'lua_strings.dart';

const earwigoPalette =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789@.-~';

enum EarwigoMethod { gsubWig, wwbDeobf }

/// Macht einen Text aus dem Lua-Code wieder lesbar.
String deobfuscateEarwigo(String source, EarwigoMethod method) {
  var text = source.replaceAll('&nbsp;', ' ');
  if (method == EarwigoMethod.gsubWig) {
    return bytesToText(_shift(luaBytes(text), 1, _marks));
  }
  // Diese Zeichenfolgen zählen als ein Zeichen und bleiben stehen.
  const entities = {'&lt;': 4, '&gt;': 5, '&amp;': 6};
  for (final MapEntry(key: entity, value: code) in entities.entries) {
    text = text.replaceAll(entity, String.fromCharCode(code));
  }
  text = bytesToText(_shift(luaBytes(text), -1, _marks));
  for (final MapEntry(key: entity, value: code) in entities.entries) {
    text = text.replaceAll(String.fromCharCode(code), entity);
  }
  return text;
}

/// Umkehrung von [deobfuscateEarwigo].
String obfuscateEarwigo(String text, EarwigoMethod method) => bytesToText(
  _shift(
    utf8.encode(text),
    method == EarwigoMethod.wwbDeobf ? 1 : -1,
    const {},
  ),
).replaceAll('\n', r'\n');

/// Zeichen, die für Teile von `<BR>` und für nichts stehen.
const _marks = {1: 'B', 2: 'R', 3: ''};

List<int> _shift(List<int> bytes, int direction, Map<int, String> marks) => [
  for (final (i, byte) in bytes.indexed)
    if (earwigoPalette.indexOf(String.fromCharCode(byte)) case final index
        when index >= 0)
      earwigoPalette.codeUnitAt(
        (index + direction * (i % 8 + 9)) % earwigoPalette.length,
      )
    else if (marks[byte] case final mark?)
      ...mark.codeUnits
    else
      byte,
];
