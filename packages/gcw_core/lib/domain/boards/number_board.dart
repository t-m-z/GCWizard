/// Bretter, auf denen in jeder Gruppe von neun Kästchen jede Ziffer genau einmal
/// steht: Sudoku und seine Verwandten (ARC-027).
library;

/// Ein Brett mit 81 Kästchen. Reihe für Reihe durchgezählt.
final class NumberBoard {
  /// Kästchen je Reihe.
  final List<int> rows;

  /// Gruppen aus neun Kästchen.
  final List<List<int>> units;

  /// Je Kästchen alle, die eine andere Ziffer haben müssen.
  final List<Set<int>> peers;

  /// [alsoDifferent] sind weitere Paare außerhalb der Gruppen.
  factory NumberBoard(
    List<int> rows,
    List<List<int>> units, {
    Iterable<(int, int)> alsoDifferent = const [],
  }) {
    final peers = [for (var i = 0; i < _cells; i++) <int>{}];
    for (final unit in units) {
      for (final cell in unit) {
        peers[cell].addAll(unit.where((other) => other != cell));
      }
    }
    for (final (a, b) in alsoDifferent) {
      peers[a].add(b);
      peers[b].add(a);
    }
    return NumberBoard._(rows, units, peers);
  }

  const NumberBoard._(this.rows, this.units, this.peers);

  static const _cells = 81;

  /// Kästchen, deren Wert einem anderen widerspricht.
  Set<int> conflicts(List<Object?> values) => {
    for (final (cell, value) in values.indexed)
      if (value != null && peers[cell].any((other) => values[other] == value))
        cell,
  };

  /// Sucht alle Ergänzungen von [given] (0 ist leer). Jeder Schritt liefert eine
  /// Lösung oder `null`, damit der Lauf zwischendurch anhalten kann.
  Iterable<List<int>?> solutions(List<int> given) sync* {
    final start = List.filled(_cells, _all);
    for (final (cell, digit) in given.indexed) {
      if (digit > 0 && !_set(start, cell, 1 << digit)) return;
    }
    if (!_fillSingles(start)) return;
    final open = [start];
    while (open.isNotEmpty) {
      final masks = open.removeLast();
      var cell = -1, fewest = 10;
      for (var i = 0; i < _cells; i++) {
        final count = _count(masks[i]);
        if (count > 1 && count < fewest) (cell, fewest) = (i, count);
      }
      if (cell < 0) {
        yield [for (final mask in masks) mask.bitLength - 1];
        continue;
      }
      // Rückwärts, damit die kleinste Ziffer zuerst drankommt.
      for (var digit = 9; digit > 0; digit--) {
        final bit = 1 << digit;
        if (masks[cell] & bit == 0) continue;
        final next = [...masks];
        if (_set(next, cell, bit) && _fillSingles(next)) open.add(next);
      }
      yield null;
    }
  }

  /// Bits 1 bis 9: mögliche Ziffern.
  static const _all = 0x3FE;

  static int _count(int mask) {
    var count = 0;
    for (var rest = mask; rest != 0; rest &= rest - 1) {
      count++;
    }
    return count;
  }

  /// Setzt eine Ziffer und streicht sie bei allen anderen. `false` bei einem
  /// Widerspruch.
  bool _set(List<int> masks, int cell, int bit) {
    if (masks[cell] & bit == 0) return false;
    if (masks[cell] == bit && _settled(masks, cell, bit)) return true;
    masks[cell] = bit;
    final fixed = [cell];
    while (fixed.isNotEmpty) {
      final next = fixed.removeLast(), bit = masks[next];
      for (final peer in peers[next]) {
        if (masks[peer] & bit == 0) continue;
        final rest = masks[peer] & ~bit;
        if (rest == 0) return false;
        masks[peer] = rest;
        if (rest & (rest - 1) == 0) fixed.add(peer);
      }
    }
    return true;
  }

  bool _settled(List<int> masks, int cell, int bit) =>
      peers[cell].every((peer) => masks[peer] & bit == 0);

  /// Setzt Ziffern, für die eine Gruppe nur noch einen Platz hat.
  bool _fillSingles(List<int> masks) {
    var changed = true;
    while (changed) {
      changed = false;
      for (final unit in units) {
        for (var bit = 2; bit <= 1 << 9; bit <<= 1) {
          var places = 0, last = 0;
          for (final cell in unit) {
            if (masks[cell] & bit != 0) {
              places++;
              last = cell;
            }
          }
          if (places == 0) return false;
          if (places == 1 && masks[last] != bit) {
            if (!_set(masks, last, bit)) return false;
            changed = true;
          }
        }
      }
    }
    return true;
  }
}

/// Reihen, Spalten und neun Blöcke.
final sudokuBoard = NumberBoard(List.filled(9, 9), [
  for (var i = 0; i < 9; i++) ...[
    [for (var k = 0; k < 9; k++) i * 9 + k],
    [for (var k = 0; k < 9; k++) k * 9 + i],
    [for (var k = 0; k < 9; k++) (i ~/ 3 * 3 + k ~/ 3) * 9 + i % 3 * 3 + k % 3],
  ],
]);
