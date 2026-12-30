/// Text umkehren. Zeichen aus zwei Code-Einheiten (Emojis) bleiben heil.
/// Blöcke trennt ein Leerzeichen oder Zeilenumbruch.
library;

final _separator = RegExp('[ \n]');

String reverseText(String text) =>
    String.fromCharCodes(text.runes.toList().reversed);

/// Die Trennzeichen bleiben in ihrer Reihenfolge.
String reverseBlocks(String text) {
  final blocks = text.split(_separator).reversed.toList();
  final separators = _separator.allMatches(text).map((match) => match[0]!);
  return [
    blocks.first,
    for (final (i, separator) in separators.indexed) ...[
      separator,
      blocks[i + 1],
    ],
  ].join();
}

String reverseInBlocks(String text) =>
    text.splitMapJoin(_separator, onNonMatch: reverseText);
