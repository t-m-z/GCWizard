/// Porta: Je zwei benachbarte Schlüsselbuchstaben teilen sich ein Alphabet, das
/// die erste Alphabethälfte mit der verschobenen zweiten tauscht. Darum ist
/// Ver- und Entschlüsseln dasselbe.
library;

const _letters26 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Portas Alphabet. https://www.dcode.fr/chiffre-porta: elf Alphabete, eins für
/// jedes Paar AB, CD, EF, GH, IL, MN, OP, QR, ST, VX, YZ.
const _letters22 = 'ABCDEFGHILMNOPQRSTVXYZ';

/// Andere Zeichen als die des Alphabets entfallen. `null`, wenn der Schlüssel
/// keinen Buchstaben des Alphabets enthält.
String? porta(
  String text,
  String key, {
  bool classic = false,
  bool reverse = false,
}) {
  final letters = classic ? _letters22 : _letters26;
  final half = letters.length ~/ 2;
  List<int> positions(String text) => [
    for (final char in text.toUpperCase().split(''))
      if (letters.contains(char)) letters.indexOf(char),
  ];
  final rows = [for (final position in positions(key)) position ~/ 2];
  if (rows.isEmpty) return null;
  final buffer = StringBuffer();
  for (final (i, position) in positions(text).indexed) {
    final row = rows[i % rows.length];
    final shift = reverse ? row : -row;
    buffer.write(
      letters[position < half
          ? (position + shift) % half + half
          : (position - half - shift) % half],
    );
  }
  return '$buffer';
}
