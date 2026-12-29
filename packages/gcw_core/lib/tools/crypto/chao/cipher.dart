/// Chaocipher: zwei Alphabete, die sich nach jedem Buchstaben ändern.
library;

const _nadir = 13;

/// Zeichen außerhalb des Alphabets entfallen, die Ausgabe ist groß.
String chao(
  String text, {
  required String cipherAlphabet,
  required String plainAlphabet,
  required bool decrypt,
}) {
  var cipher = cipherAlphabet.split('');
  var plain = plainAlphabet.split('');
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final index = (decrypt ? cipher : plain).indexOf(char.toUpperCase());
    if (index < 0) continue;
    buffer.write((decrypt ? plain : cipher)[index]);
    // Der benutzte Buchstabe kommt nach oben, beim Klartext eins weiter. Dann
    // wandert der zweite (Klartext: dritte) Buchstabe an den tiefsten Punkt.
    cipher = _turn(cipher, index);
    cipher.insert(_nadir, cipher.removeAt(1));
    plain = _turn(plain, index + 1);
    plain.insert(_nadir, plain.removeAt(2));
  }
  return '$buffer';
}

List<String> _turn(List<String> letters, int count) => [
  ...letters.skip(count),
  ...letters.take(count),
];
