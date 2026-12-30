/// Trifid: Jedes Zeichen hat drei Ziffern (Quadrat, Zeile, Spalte). Je Block
/// stehen erst alle Quadrate, dann alle Zeilen, dann alle Spalten; drei
/// Ziffern in Folge ergeben das neue Zeichen.
library;

import 'dart:math';

const _az = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// 27 Zeichen: erst die aus [key], dann der Rest des Alphabets, zuletzt `+`,
/// falls [key] kein eigenes 27. Zeichen nennt. `null` bei mehreren davon.
String? trifidLetters(String key, {required bool reverse}) {
  final letters = {
    ...key.toUpperCase().replaceAll(RegExp(r'\s'), '').split(''),
    ...reverse ? _az.split('').reversed : _az.split(''),
  }..remove('');
  if (letters.length > 27) return null;
  if (letters.length < 27) letters.add('+');
  return letters.join();
}

/// Zeichen, die nicht in [letters] stehen, entfallen.
String trifid(String text, String letters, int block, {required bool decrypt}) {
  final indexes = [
    for (final char in text.toUpperCase().split(''))
      if (char.isNotEmpty && letters.contains(char)) letters.indexOf(char),
  ];
  final buffer = StringBuffer();
  for (var start = 0; start < indexes.length; start += block) {
    final part = indexes.sublist(start, min(start + block, indexes.length));
    final n = part.length;
    final digits = decrypt
        ? [
            for (final i in part) ...[i ~/ 9, i ~/ 3 % 3, i % 3],
          ]
        : [
            for (final i in part) i ~/ 9,
            for (final i in part) i ~/ 3 % 3,
            for (final i in part) i % 3,
          ];
    for (var i = 0; i < n; i++) {
      final (a, b, c) = decrypt
          ? (digits[i], digits[n + i], digits[2 * n + i])
          : (digits[3 * i], digits[3 * i + 1], digits[3 * i + 2]);
      buffer.write(letters[9 * a + 3 * b + c]);
    }
  }
  return '$buffer';
}

/// Die drei Quadrate untereinander, für Festbreite: links Quadrat und Zeile,
/// oben die Spalte. Nebeneinander sind sie für ein Handy zu breit.
String trifidGrid(String letters) => [
  '   | 1 2 3',
  for (var square = 0; square < 3; square++) ...[
    '---+------',
    for (var row = 0; row < 3; row++)
      '${square + 1}${row + 1} | ${letters.substring(9 * square + 3 * row, 9 * square + 3 * row + 3).split('').join(' ')}',
  ],
].join('\n');
