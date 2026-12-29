/// „Schau und sprich“: Jede Gruppe gleicher Zeichen wird zu Anzahl + Zeichen
/// (`1211` → `111221`). Gruppen über neun Zeichen werden geteilt.
library;

final _group = RegExp(r'(.)\1*', unicode: true);

String lookAndSay(String input) => input.replaceAllMapped(_group, (match) {
  final buffer = StringBuffer();
  for (var rest = match[0]!.runes.length; rest > 0; rest -= 9) {
    buffer.write('${rest > 9 ? 9 : rest}${match[1]}');
  }
  return buffer.toString();
});

/// Der Text, den [text] beschreibt: `3A2B` → `AAABB`. `null`, wenn [text] nicht
/// aus Paaren von Anzahl und Zeichen besteht oder [lookAndSay] ihn nie so
/// schreiben würde (`1A1A` hieße `2A`).
String? lookAndSayReverse(String text) {
  final characters = text.runes.toList();
  if (characters.isEmpty || characters.length.isOdd) return null;
  final buffer = StringBuffer();
  for (var i = 0; i < characters.length; i += 2) {
    final count = characters[i] - 0x30;
    if (count < 1 || count > 9) return null;
    buffer.write(String.fromCharCode(characters[i + 1]) * count);
  }
  final before = buffer.toString();
  return lookAndSay(before) == text ? before : null;
}
