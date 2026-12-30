import 'dart:convert';

import 'package:gc_wizard/tools/wherigo/krevo/logic/readustring.dart';

int find(String palette, String char) {
  for (int i = 0; i < palette.length; i++) {
    if (palette[i] == char) return (i + 1);
  }
  return -1;
}

const _ROT_PALETTE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789@.-~";

// '\001', '\002' and '\003' stand for parts of '<BR>'
const _MAGIC = {1: 'B', 2: 'R', 3: ''};

/// Shifts the characters of a string from the Lua code. Lua counts bytes: An umlaut counts two, an escape
/// sequence like '\001' or '\n' counts one.
String _rotate(String str, int direction, {required bool keepEscapes}) {
  const palette = _ROT_PALETTE;
  var result = '';
  var position = 0;

  for (var match in RegExp(r'\\(\d{1,3}|\D)|.', dotAll: true, unicode: true).allMatches(str)) {
    var c = match.group(0)!;
    var bytes = utf8.encode(c).length;
    var escaped = match.group(1);
    if (escaped != null) {
      bytes = 1;
      var number = int.tryParse(escaped);
      if (number != null) {
        c = String.fromCharCode(number);
      } else if (!keepEscapes) {
        c = luaStringToString(c);
      }
    }

    var index = c.length == 1 ? palette.indexOf(c) : -1;
    if (index >= 0) {
      c = palette[(index + direction * (position % 8 + 9)) % palette.length];
    } else if (c.length == 1) {
      c = _MAGIC[c.codeUnitAt(0)] ?? c;
    }
    result += c;
    position += bytes;
  }

  return decodeUtf8Characters(result);
}

String gsub_wig(String str) {
  return _rotate(str.replaceAll('&nbsp;', ' '), 1, keepEscapes: true);
}

String wwb_deobf(String str) {
  // Qo, fwt! Rtq4 x82 üos6quv e2s67ko2qvqwN eyp o2wnpl457 -n1oq0 sq0p tvs6 n135 5tsq3 zvqw91H<\001\002>\n\003\003\003\003Xrut3 ctq o01n Rqts282äzqs -rooq4 p3 ss3r1 fuk4. 82t 5p3yo78nx evs tj2 SrzäwnpJ
  // He, Sie! Hier ist überall Sperrbereich. Und angefasst werden darf hier erst recht nichts.<BR>
  // Legen Sie alle Gegenstände wieder an ihren Platz und verlassen Sie das Gelände.
  str = str
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '\u0004')
      .replaceAll('&gt;', '\u0005')
      .replaceAll('&amp;', '\u0006');

  return _rotate(str, -1, keepEscapes: false)
      .replaceAll('\u0004', '&lt;')
      .replaceAll('\u0005', '&gt;')
      .replaceAll('\u0006', '&amp;');
}
