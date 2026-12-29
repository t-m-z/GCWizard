/// Hill: Rechnen mit Matrizen über den ganzen Zahlen modulo der Länge des
/// Alphabets, ohne Kommazahlen.
library;

import 'dart:math';

typedef Matrix = List<List<int>>;

/// Schreibt [key] Zeile für Zeile in die Matrix; was fehlt, füllt das Alphabet
/// von vorn auf. `null`, wenn kein Zeichen von [key] im Alphabet steht.
Matrix? hillMatrix(String key, int size, String alphabet) {
  final values = [
    for (final char in key.toUpperCase().split(''))
      if (char.isNotEmpty && alphabet.contains(char)) alphabet.indexOf(char),
  ];
  if (values.isEmpty) return null;
  int at(int i) => i < values.length
      ? values[i]
      : min(i - values.length, alphabet.length - 1);
  return [
    for (var row = 0; row < size; row++)
      [for (var column = 0; column < size; column++) at(row * size + column)],
  ];
}

/// Umkehrmatrix modulo [modulus] oder `null`. Der Euklidische Algorithmus
/// zwischen den Zeilen kommt ohne Division aus und gilt darum auch, wenn
/// [modulus] keine Primzahl ist.
Matrix? invertMatrix(Matrix matrix, int modulus) {
  final n = matrix.length;
  final rows = [
    for (final (i, row) in matrix.indexed)
      [...row, for (var j = 0; j < n; j++) i == j ? 1 : 0],
  ];
  void subtract(int target, int source, int factor) {
    for (var j = 0; j < 2 * n; j++) {
      rows[target][j] = (rows[target][j] - factor * rows[source][j]) % modulus;
    }
  }

  for (var c = 0; c < n; c++) {
    for (var r = c + 1; r < n; r++) {
      while (rows[r][c] != 0) {
        subtract(c, r, rows[c][c] ~/ rows[r][c]);
        final swap = rows[c];
        rows[c] = rows[r];
        rows[r] = swap;
      }
    }
    if (rows[c][c].gcd(modulus) != 1) return null;
    final inverse = rows[c][c].modInverse(modulus);
    rows[c] = [for (final value in rows[c]) value * inverse % modulus];
    for (var r = 0; r < c; r++) {
      subtract(r, c, rows[r][c]);
    }
  }
  return [for (final row in rows) row.sublist(n)];
}

/// Zeichen außerhalb des Alphabets behalten ihren Platz. Die letzte Gruppe wird
/// mit [fill] ergänzt; `null`, wenn das nötig, aber nicht möglich ist.
String? hill(
  String text,
  Matrix matrix,
  String alphabet, {
  required String fill,
}) {
  final upper = [for (final char in text.split('')) char.toUpperCase()];
  bool known(String char) => char.isNotEmpty && alphabet.contains(char);
  final values = [
    for (final char in upper)
      if (known(char)) alphabet.indexOf(char),
  ];
  final size = matrix.length;
  if (values.length % size != 0) {
    if (fill.length != 1 || !known(fill)) return null;
    while (values.length % size != 0) {
      values.add(alphabet.indexOf(fill));
    }
  }
  final converted = [
    for (var start = 0; start < values.length; start += size)
      for (final row in matrix)
        alphabet[[for (var i = 0; i < size; i++) row[i] * values[start + i]]
                .reduce((a, b) => a + b) %
            alphabet.length],
  ];
  var next = 0;
  final buffer = StringBuffer();
  for (final (i, char) in upper.indexed) {
    buffer.write(known(char) ? converted[next++] : text[i]);
  }
  buffer.writeAll(converted.skip(next));
  return '$buffer';
}
