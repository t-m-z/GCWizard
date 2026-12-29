/// Verschleierte Texte und Hashwerte von Urwigo (ARC-027).
library;

import 'dart:convert';

import 'earwigo.dart';
import 'lua_strings.dart';

/// Liest [source] mit der Tabelle [dtable], beide wie im Lua-Code. `null`, wenn
/// die Tabelle zu kurz ist.
String? deobfuscateUrwigo(String source, String dtable) {
  if (dtable == earwigoPalette) {
    return deobfuscateEarwigo(source, EarwigoMethod.gsubWig);
  }
  final table = luaBytes(dtable);
  final bytes = <int>[];
  for (final byte in luaBytes(source)) {
    if (byte == 0 || byte > 127) {
      bytes.add(byte);
    } else if (byte <= table.length) {
      bytes.add(table[byte - 1]);
    } else {
      return null;
    }
  }
  return bytesToText(bytes);
}

/// Umkehrung von [deobfuscateUrwigo]. `null`, wenn der Tabelle ein Zeichen fehlt.
String? obfuscateUrwigo(String text, String dtable) {
  final table = luaBytes(dtable);
  final bytes = <int>[];
  for (final byte in utf8.encode(text)) {
    final index = byte > 127 ? byte - 1 : table.indexOf(byte);
    if (index < 0 || (byte <= 127 && index > 126)) return null;
    bytes.add(index + 1);
  }
  return luaSource(bytes);
}

/// Kleinster Wert, den [urwigoHash] nicht mehr liefert.
const urwigoHashLimit = 65535;

/// Der Hash, mit dem Urwigo Antworten vergleicht, eine Fassung des Verfahrens
/// von Robert Sedgewick. Groß und klein ist bei A bis Z egal.
int urwigoHash(String answer) {
  var factor = 63689;
  var hash = 0;
  for (final byte in utf8.encode(answer)) {
    final lower = byte >= 65 && byte <= 90 ? byte + 32 : byte;
    hash = (hash * factor + lower) % urwigoHashLimit;
    factor = factor * 378551 % urwigoHashLimit;
  }
  return hash;
}

/// Die kürzeste Antwort aus den Zeichen [alphabet] mit dem Hash [hash], bei
/// gleicher Länge die erste nach dem Alphabet. Zahlen beginnen nicht mit 0.
/// `null` über [maxLength] Zeichen.
Future<String?> findUrwigoAnswer(
  int hash,
  String alphabet,
  int maxLength,
  Future<void> Function() checkpoint,
) async {
  final factors = [63689];
  for (var length = 1; length <= maxLength; length++) {
    // Der Hash ist die Summe der Zeichen, jedes mit dem Gewicht seiner Stelle.
    final weights = List.filled(length, 1);
    for (var i = length - 2; i >= 0; i--) {
      weights[i] = weights[i + 1] * factors[i + 1] % urwigoHashLimit;
    }
    factors.add(factors.last * 378551 % urwigoHashLimit);
    final indexes = List.filled(length, 0);
    if (length > 1 && alphabet.startsWith('0')) indexes[0] = 1;
    var sum = 0;
    for (final (i, weight) in weights.indexed) {
      final character = alphabet.codeUnitAt(indexes[i]);
      sum = (sum + weight * character) % urwigoHashLimit;
    }
    for (var tried = 0; ; tried++) {
      if (tried % 100000 == 0) await checkpoint();
      if (sum == hash) return indexes.map((i) => alphabet[i]).join();
      var i = length - 1;
      while (i >= 0 && indexes[i] == alphabet.length - 1) {
        sum = (sum - weights[i] * (alphabet.length - 1)) % urwigoHashLimit;
        indexes[i--] = 0;
      }
      if (i < 0) break;
      sum = (sum + weights[i]) % urwigoHashLimit;
      indexes[i]++;
    }
  }
  return null;
}
