/// Rechnen mit Münzen auf Linien, je Reihe ein römisches Zahlzeichen.
///
/// Beim Addieren wandern die Münzen von rechts nach links; liegen dort zu viele,
/// werden sie gegen eine Münze der nächsten Reihe getauscht. Beim Abziehen
/// nimmt man links und rechts je eine Münze weg und wechselt bei Bedarf.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

const _letters = ['M', 'D', 'C', 'L', 'X', 'V', 'I'];
const _values = [1000, 500, 100, 50, 10, 5, 1];

/// So viele Münzen passen in eine Reihe.
const _places = [4, 1, 4, 1, 4, 1, 4];

/// Größte Zahl, die auf eine Seite des Tischs passt.
const _largest = 4999;

const _minus = 'minus';

/// Ein Zustand des Tischs: Münzen je Reihe, oben zuerst.
typedef CoinTable = ({List<int> left, List<int> right});

List<int> coinsOf(int number) => [
  number ~/ _values.first,
  for (var row = 1; row < _values.length; row++)
    number % _values[row - 1] ~/ _values[row],
];

int coinsValue(List<int> coins) =>
    [for (final (row, count) in coins.indexed) count * _values[row]]
        .fold(0, (a, b) => a + b);

String coinsRoman(List<int> coins) =>
    [for (final (row, count) in coins.indexed) _letters[row] * count].join();

/// Alle Zustände vom Anfang bis zum Ergebnis. [minus] zieht die rechte Seite
/// ab; sie darf dann nicht größer sein als die linke.
List<CoinTable> coinSteps(int left, int right, {required bool minus}) {
  final steps = [(left: coinsOf(left), right: coinsOf(right))];
  while (true) {
    final next = (minus ? _subtract : _add)(steps.last);
    if (next == null) return steps;
    steps.add(next);
  }
}

CoinTable? _add(CoinTable table) {
  final left = [...table.left], right = [...table.right];
  final full = [
    for (var row = 1; row < left.length; row++)
      if (left[row] > _places[row]) row,
  ].firstOrNull;
  if (full != null) {
    left[full] -= _places[full] + 1;
    left[full - 1]++;
    return (left: left, right: right);
  }
  final lowest = right.lastIndexWhere((count) => count > 0);
  if (lowest < 0) return null;
  right[lowest]--;
  left[lowest]++;
  return (left: left, right: right);
}

CoinTable? _subtract(CoinTable table) {
  final left = [...table.left], right = [...table.right];
  final highest = right.indexWhere((count) => count > 0);
  if (highest < 0) return null;
  if (left[highest] > 0) {
    left[highest]--;
    right[highest]--;
  } else {
    // Die nächsthöhere Münze wechseln.
    final from = left.lastIndexWhere((count) => count > 0, highest);
    left[from]--;
    left[from + 1] += _places[from + 1] + 1;
  }
  return (left: left, right: right);
}

/// Liest `27+15` oder `27-15`; eine Zahl allein liegt links. `null`, wenn es
/// keine solche Rechnung ist oder eine Zahl nicht auf den Tisch passt.
({int left, int right, bool minus})? readCalculation(String text) {
  final match = RegExp(r'^([0-9]{1,9})(?:([-+−–])([0-9]{1,9}))?$')
      .firstMatch(text.replaceAll(RegExp(r'\s'), ''));
  if (match == null) return null;
  final left = int.parse(match[1]!), right = int.parse(match[3] ?? '0');
  if (left > _largest || right > _largest) return null;
  return (left: left, right: right, minus: (match[2] ?? '+') != '+');
}

/// Münzen antippen legt sie auf den Tisch oder nimmt sie weg, das Zeichen in
/// der Mitte schaltet zwischen Plus und Minus um.
final coinInput = DisplayInput(
  segments: [
    for (final side in ['l', 'r'])
      for (final (row, places) in _places.indexed)
        for (var i = 1; i <= places; i++) _coin(side, row, i),
    _minus,
  ],
  scene: (lit) =>
      coinScene(_table(lit), minus: lit.contains(_minus), empty: true),
  tap: (lit, segment) {
    if (segment == _minus) return DisplayInput.toggleSegment(lit, segment);
    final (:left, :right) = _table(lit);
    final coins = segment.startsWith('l') ? left : right;
    coins[_letters.indexOf(segment[1].toUpperCase())] += lit.contains(segment)
        ? -1
        : 1;
    return _lit((left: left, right: right), minus: lit.contains(_minus));
  },
  notation: (
    read: (token) => switch (readCalculation(token)) {
      (:final left, :final right, :final minus) => _lit((
        left: coinsOf(left),
        right: coinsOf(right),
      ), minus: minus),
      null => null,
    },
    write: (lit) {
      final (:left, :right) = _table(lit);
      if (lit.isEmpty) return null;
      return '${coinsValue(left)}${lit.contains(_minus) ? '-' : '+'}'
          '${coinsValue(right)}';
    },
    example: '27+15',
  ),
  side: 360,
);

String _coin(String side, int row, int number) =>
    '$side${_letters[row].toLowerCase()}$number';

CoinTable _table(Set<String> lit) {
  List<int> side(String name) => [
    for (final (row, places) in _places.indexed)
      [
        for (var i = 1; i <= places; i++)
          if (lit.contains(_coin(name, row, i))) i,
      ].length,
  ];
  return (left: side('l'), right: side('r'));
}

Set<String> _lit(CoinTable table, {required bool minus}) => {
  for (final (name, coins) in [('l', table.left), ('r', table.right)])
    for (final (row, count) in coins.indexed)
      for (var i = 1; i <= count; i++) _coin(name, row, i),
  if (minus) _minus,
};

/// Der Tisch von oben. Mit [empty] sind auch die leeren Plätze zu sehen.
PainterScene coinScene(
  CoinTable table, {
  required bool minus,
  bool empty = false,
}) {
  // Beim Addieren liegen links kurz bis zu neun M; vier davon stehen über den
  // anderen.
  final top = empty || table.left.first < 5 ? 0.0 : 1.0;
  const middle = 6.25;
  double y(int row) => top + row + 0.5;
  // Links wächst die Reihe von der Mitte nach links, rechts nach rechts.
  double x(bool left, int row, int i) {
    final place = _places[row] == 1 ? i + 1 : i;
    return left ? middle - 0.75 - place : middle + 0.75 + place;
  }

  final shapes = <PainterShape>[
    for (var row = 0; row < _letters.length; row++) ...[
      if (row.isEven)
        for (final from in [0.9, middle + 1.15])
          PainterPolygon(
            rectOutline(from, y(row) - 0.03, 4.2, 0.06),
            color: mastColor,
          ),
      PainterText(middle, y(row), _letters[row], size: 0.8, color: mastColor),
    ],
  ];
  for (final (left, coins) in [(true, table.left), (false, table.right)]) {
    for (final (row, count) in coins.indexed) {
      final shown = empty ? _places[row] : count;
      for (var i = 1; i <= shown; i++) {
        final id = _coin(left ? 'l' : 'r', row, i);
        final above = row == 0 && i > 4;
        final cx = x(left, row, above ? i - 4 : i), cy = above ? 0.5 : y(row);
        shapes.add(PainterCircle(cx, cy, 0.38, tone: toneOf(i <= count)));
        if (empty) {
          shapes.add(
            PainterPolygon(
              rectOutline(cx - 0.5, cy - 0.5, 1, 1),
              id: id,
              color: invisible,
            ),
          );
        }
      }
    }
  }
  if (empty) {
    final cy = y(_letters.length) + 0.2;
    shapes.addAll([
      PainterPolygon(rectOutline(middle - 0.4, cy - 0.08, 0.8, 0.16)),
      if (!minus)
        PainterPolygon(rectOutline(middle - 0.08, cy - 0.4, 0.16, 0.8)),
      PainterPolygon(
        rectOutline(middle - 0.7, cy - 0.7, 1.4, 1.4),
        id: _minus,
        color: invisible,
      ),
    ]);
  }
  return PainterScene(
    middle * 2,
    top + _letters.length + (empty ? 1.4 : 0),
    shapes,
  );
}
