/// Regeln: bei wie vielen lebenden Nachbarn eine Zelle überlebt oder entsteht.
library;

import 'dart:typed_data';

import '../../_common/cell_grid.dart';

final class LifeRules {
  /// Neun Werte für 0 bis 8 Nachbarn.
  final List<bool> survive, birth;

  const LifeRules._(this.survive, this.birth);

  /// Aus Ziffern wie `23` und `3`.
  factory LifeRules(String survive, String birth) => LifeRules._(
    [for (var i = 0; i <= 8; i++) survive.contains('$i')],
    [for (var i = 0; i <= 8; i++) birth.contains('$i')],
  );

  /// Dieselbe Welt mit vertauschten Rollen von lebend und tot.
  LifeRules get inverse => LifeRules._(
    [for (var i = 0; i <= 8; i++) !birth[8 - i]],
    [for (var i = 0; i <= 8; i++) !survive[8 - i]],
  );

  /// Übliche Schreibweise, zum Beispiel `B3/S23`.
  @override
  String toString() {
    String digits(List<bool> counts) => [
      for (final (i, yes) in counts.indexed)
        if (yes) i,
    ].join();
    return 'B${digits(birth)}/S${digits(survive)}';
  }
}

const _known = {
  'conway': ('23', '3'),
  'copy': ('1357', '1357'),
  's3_b3': ('3', '3'),
  's13_b3': ('13', '3'),
  's34_b3': ('34', '3'),
  's35_b3': ('35', '3'),
  's2_b3': ('2', '3'),
  's24_b3': ('24', '3'),
  's245_b3': ('245', '3'),
  's125_b36': ('125', '36'),
};

/// Regeln zu einer Auswahl des Formulars.
LifeRules rulesFor(String choice, String survive, String birth) {
  const inverse = 'inverse_';
  final name = choice.replaceFirst(inverse, '');
  final (s, b) = _known[name] ?? (survive, birth);
  final rules = LifeRules(s, b);
  return choice.startsWith(inverse) ? rules.inverse : rules;
}

/// Der nächste Schritt. Außerhalb der Welt ist alles tot; bei einer [round]en
/// Welt geht es am gegenüberliegenden Rand weiter.
CellGrid nextStep(CellGrid world, LifeRules rules, {required bool round}) {
  final CellGrid(:width, :height, :cells) = world;
  final next = Uint8List(cells.length);
  for (var y = 0; y < height; y++) {
    final up = y > 0
        ? (y - 1) * width
        : round
        ? (height - 1) * width
        : -1;
    final down = y < height - 1
        ? (y + 1) * width
        : round
        ? 0
        : -1;
    final here = y * width;
    for (var x = 0; x < width; x++) {
      final left = x > 0
          ? x - 1
          : round
          ? width - 1
          : -1;
      final right = x < width - 1
          ? x + 1
          : round
          ? 0
          : -1;
      var count = 0;
      if (left >= 0) {
        count += cells[here + left];
        if (up >= 0) count += cells[up + left];
        if (down >= 0) count += cells[down + left];
      }
      if (right >= 0) {
        count += cells[here + right];
        if (up >= 0) count += cells[up + right];
        if (down >= 0) count += cells[down + right];
      }
      if (up >= 0) count += cells[up + x];
      if (down >= 0) count += cells[down + x];
      final alive = cells[here + x] == 1;
      if ((alive ? rules.survive : rules.birth)[count]) next[here + x] = 1;
    }
  }
  return CellGrid(width, height, next);
}
