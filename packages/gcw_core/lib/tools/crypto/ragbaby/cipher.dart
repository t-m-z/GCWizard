/// Ragbaby: Der erste Buchstabe des ersten Wortes wandert um 1, der nächste um
/// 2. Jedes weitere Wort beginnt um eins höher.
library;

import '../../../domain/rotation/rotation.dart';

const _alphabets = {
  '24': 'ABCDEFGHIKLMNOPQRSTUVWYZ',
  '26': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
  '36': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
};

/// Zuerst die Zeichen aus [key], jedes einmal, dann der Rest.
String ragbabyAlphabet(String key, String type) {
  final letters = _alphabets[type]!;
  return {
    for (final char in key.toUpperCase().split(''))
      if (letters.contains(char)) char,
    ...letters.split(''),
  }.join();
}

/// Mit [merge] wird J zu I und X zu W. Leerraum zwischen Wörtern wird zu einem
/// Leerzeichen; Zeichen außerhalb des Alphabets bleiben und zählen nicht.
String ragbaby(
  String text,
  String alphabet, {
  required bool merge,
  required bool decrypt,
}) {
  if (merge) {
    text = text
        .replaceAll('X', 'W')
        .replaceAll('x', 'w')
        .replaceAll('J', 'I')
        .replaceAll('j', 'i');
  }
  return [
    for (final (index, word) in text.split(RegExp(r'\s+')).indexed)
      _word(word, alphabet, index + 1, decrypt),
  ].join(' ');
}

String _word(String word, String alphabet, int shift, bool decrypt) {
  final buffer = StringBuffer();
  for (final char in word.split('')) {
    final known = alphabet.contains(char.toUpperCase());
    buffer.write(
      known
          ? rotateText(char, decrypt ? -shift : shift, alphabet: alphabet)
          : char,
    );
    if (known) shift++;
  }
  return '$buffer';
}
