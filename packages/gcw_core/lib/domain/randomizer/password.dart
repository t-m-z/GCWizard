/// Passwörter aus einer langen Startzahl (ARC-027).
library;

import 'dart:math';

import '../hashes/hashes.dart';

/// [count] Passwörter aus je [length] Zeichen von [characters].
///
/// Anders als `SeededRandom` lässt sich von einem Passwort nicht auf die übrigen
/// schließen: Der Zufall ist SHA-256 über Startzahl und Zähler.
List<String> randomPasswords(
  String seed,
  List<String> characters, {
  required int count,
  required int length,
}) {
  final random = _HashRandom(seed);
  return [
    for (var i = 0; i < count; i++)
      [
        for (var j = 0; j < length; j++)
          characters[random.nextInt(characters.length)],
      ].join(),
  ];
}

final class _HashRandom {
  _HashRandom(this._seed);

  final String _seed;
  var _block = '';
  var _position = 0;
  var _counter = 0;

  /// Gleichverteilt von 0 bis [max] - 1; [max] höchstens 2^16.
  int nextInt(int max) {
    final limit = 0x10000 - 0x10000 % max;
    while (true) {
      if (_position == _block.length) {
        _block = hashText('sha256', '$_seed:${_counter++}');
        _position = 0;
      }
      final value = int.parse(
        _block.substring(_position, _position += 4),
        radix: 16,
      );
      if (value < limit) return value % max;
    }
  }
}

/// Stärke in Bit, geschätzt aus den Arten von Zeichen im Passwort.
double passwordEntropy(String text) {
  bool has(String pattern) => RegExp(pattern).hasMatch(text);
  var symbols =
      (has('[0-9]') ? 10 : 0) +
      (has('[A-Z]') ? 26 : 0) +
      (has('[a-z]') ? 26 : 0);
  final special = text.replaceAll(RegExp('[A-Za-z0-9]'), '').codeUnits;
  // Ein Sonderzeichen: Dann zählen alle 95 druckbaren ASCII-Zeichen.
  if (special.any((unit) => unit >= 32 && unit < 127)) symbols = 95;
  if (special.any((unit) => unit >= 160 && unit <= 255)) symbols += 95;
  final highest = special.fold(0, max);
  if (highest > 255) symbols += (1 << highest.bitLength) - 255;
  return symbols == 0 ? 0 : text.length * log(symbols) / ln2;
}
