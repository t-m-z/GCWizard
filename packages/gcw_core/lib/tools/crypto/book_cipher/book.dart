/// Ein Buch mit nummerierten Absätzen, Zeilen, Wörtern und Zeichen.
library;

import '../../../domain/text/text.dart';

/// Eine Stelle im Buch: ihre Nummern im gewählten Format und was dort steht.
typedef BookSpot = ({String position, String text});

/// Entfernt aus [text], was nicht mitzählt: die Zeichen aus [ignore] und
/// Gruppen, die nicht in [counted] stehen.
String filterBook(String text, Set<String> counted, String ignore) {
  final ignored = ignore.split('').toSet();
  return text.replaceAll('\r\n', '\n').split('').where((char) {
    if (char == '\n') return true;
    if (ignored.contains(char)) return false;
    if (RegExp(r'\s').hasMatch(char)) return counted.contains('spaces');
    if (RegExp('[A-Za-z]').hasMatch(char)) return counted.contains('letters');
    if (RegExp('[0-9]').hasMatch(char)) return counted.contains('digits');
    return stripDiacritics(char) == char || counted.contains('accents');
  }).join();
}

/// Alle Stellen in [text]. [parts] nennt die Teile einer Position, zum Beispiel
/// `[row, word]`. Zeilen zählen ohne `section` durch das ganze Buch, Zeichen im
/// jeweils genannten Teil.
Iterable<BookSpot> bookSpots(String text, List<String> parts) sync* {
  final bySection = parts.contains('section');
  final byRow = parts.contains('row');
  final byWord = parts.contains('word');
  final byChar = parts.contains('char');
  var row = 0, word = 0, char = 0;

  for (final (section, block) in text.split(RegExp(r'\n\s*\n')).indexed) {
    if (bySection) row = word = char = 0;
    for (final line in block.split('\n')) {
      final words = byWord
          ? line.split(RegExp(r'[\s.,!?\\]')).where((w) => w.isNotEmpty)
          : [line];
      // Eine Zeile ohne Wörter hat keine Nummer.
      if (words.isNotEmpty) row++;
      if (byRow) word = char = 0;
      for (final content in words) {
        word++;
        if (byWord) char = 0;
        String position([int? char]) => [
          if (bySection) section + 1,
          if (byRow) row,
          if (byWord) word,
          ?char,
        ].join('.');
        if (!byChar) {
          yield (position: position(), text: content);
          continue;
        }
        for (final letter in content.split('')) {
          if (letter.isEmpty) continue;
          yield (position: position(++char), text: letter);
        }
      }
    }
  }
}
