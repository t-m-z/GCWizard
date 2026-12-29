/// Jägerzaun: Reihenfolge, in der die Zeichen des Textes gelesen werden.
library;

import 'dart:math';

/// Zeichen `i` liegt im Zickzack auf einer der [rails] Latten, das erste schon
/// um [offset] Schritte weiter. Gelesen wird Latte für Latte. Mit [password]
/// ist zuerst die Latte dran, deren Nummer der Rang seines ersten Buchstabens
/// ist, wie in der alten App.
List<int> railFenceOrder(
  int length, {
  required int rails,
  String password = '',
  int offset = 0,
}) {
  final rows = List.generate(rails, (_) => <int>[]);
  final period = 2 * (rails - 1);
  for (var i = 0; i < length; i++) {
    final step = (i + offset) % period;
    rows[min(step, period - step)].add(i);
  }
  return [for (final rank in _ranks(password, rails)) ...rows[rank]];
}

/// Rang jedes Buchstabens im Alphabet, bei gleichen zählt der erste zuerst.
/// Fehlende Buchstaben und andere Zeichen gelten als Z.
List<int> _ranks(String password, int length) {
  final letters = password
      .toUpperCase()
      .replaceAll(RegExp('[^A-Z]'), 'Z')
      .padRight(length, 'Z');
  final sorted = List.generate(length, (i) => i)
    ..sort((a, b) {
      final order = letters.codeUnitAt(a) - letters.codeUnitAt(b);
      return order != 0 ? order : a - b;
    });
  final ranks = List.filled(length, 0);
  for (final (rank, index) in sorted.indexed) {
    ranks[index] = rank;
  }
  return ranks;
}
