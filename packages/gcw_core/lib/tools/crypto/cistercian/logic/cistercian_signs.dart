/// Zahlzeichen der Zisterzienser: ein Stab `k`, an dem in jeder Ecke eine
/// Stelle sitzt.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

const _stem = 'k';

const _arms = <String, Outline>{
  'a': [(0.0, 0.0), (25.0, 0.0), (25.0, 5.0), (5.0, 5.0)],
  'b': [(30.0, 0.0), (55.0, 0.0), (50.0, 5.0), (30.0, 5.0)],
  'c': [(0.0, 0.0), (5.0, 5.0), (5.0, 25.0), (0.0, 30.0)],
  'd': [(50.0, 5.0), (55.0, 0.0), (55.0, 30.0), (50.0, 25.0)],
  'e': [
    (5.0, 25.0),
    (5.0, 22.0),
    (12.0, 15.0),
    (15.0, 15.0),
    (15.0, 12.0),
    (22.0, 5.0),
    (25.0, 5.0),
    (25.0, 8.0),
    (18.0, 15.0),
    (15.0, 15.0),
    (15.0, 18.0),
    (8.0, 25.0),
  ],
  'f': [
    (5.0, 5.0),
    (8.0, 5.0),
    (15.0, 12.0),
    (15.0, 15.0),
    (18.0, 15.0),
    (25.0, 22.0),
    (25.0, 25.0),
    (22.0, 25.0),
    (15.0, 18.0),
    (15.0, 15.0),
    (12.0, 15.0),
    (5.0, 8.0),
  ],
  'g': [
    (30.0, 25.0),
    (30.0, 22.0),
    (37.0, 15.0),
    (40.0, 15.0),
    (40.0, 12.0),
    (47.0, 5.0),
    (50.0, 5.0),
    (50.0, 8.0),
    (43.0, 15.0),
    (40.0, 15.0),
    (40.0, 18.0),
    (33.0, 25.0),
  ],
  'h': [
    (30.0, 5.0),
    (33.0, 5.0),
    (40.0, 12.0),
    (40.0, 15.0),
    (43.0, 15.0),
    (50.0, 22.0),
    (50.0, 25.0),
    (47.0, 25.0),
    (40.0, 18.0),
    (40.0, 15.0),
    (37.0, 15.0),
    (30.0, 8.0),
  ],
  'i': [(5.0, 25.0), (25.0, 25.0), (25.0, 30.0), (0.0, 30.0)],
  'j': [(30.0, 25.0), (50.0, 25.0), (55.0, 30.0), (30.0, 30.0)],
  'k': [(25.0, 0.0), (30.0, 0.0), (30.0, 80.0), (25.0, 80.0)],
  'l': [(0.0, 50.0), (25.0, 50.0), (25.0, 55.0), (5.0, 55.0)],
  'm': [(30.0, 50.0), (55.0, 50.0), (50.0, 55.0), (30.0, 55.0)],
  'n': [(0.0, 50.0), (5.0, 55.0), (5.0, 75.0), (0.0, 80.0)],
  'o': [(50.0, 55.0), (55.0, 50.0), (55.0, 80.0), (50.0, 75.0)],
  'p': [
    (5.0, 75.0),
    (5.0, 72.0),
    (12.0, 65.0),
    (15.0, 65.0),
    (15.0, 62.0),
    (22.0, 55.0),
    (25.0, 55.0),
    (25.0, 58.0),
    (18.0, 65.0),
    (15.0, 65.0),
    (15.0, 68.0),
    (8.0, 75.0),
  ],
  'q': [
    (5.0, 55.0),
    (8.0, 55.0),
    (15.0, 62.0),
    (15.0, 65.0),
    (18.0, 65.0),
    (25.0, 72.0),
    (25.0, 75.0),
    (22.0, 75.0),
    (15.0, 68.0),
    (15.0, 65.0),
    (12.0, 65.0),
    (5.0, 58.0),
  ],
  'r': [
    (30.0, 75.0),
    (30.0, 72.0),
    (37.0, 65.0),
    (40.0, 65.0),
    (40.0, 62.0),
    (47.0, 55.0),
    (50.0, 55.0),
    (50.0, 58.0),
    (43.0, 65.0),
    (40.0, 65.0),
    (40.0, 68.0),
    (33.0, 75.0),
  ],
  's': [
    (30.0, 55.0),
    (33.0, 55.0),
    (40.0, 62.0),
    (40.0, 65.0),
    (43.0, 65.0),
    (50.0, 72.0),
    (50.0, 75.0),
    (47.0, 75.0),
    (40.0, 68.0),
    (40.0, 65.0),
    (37.0, 65.0),
    (30.0, 58.0),
  ],
  't': [(5.0, 75.0), (25.0, 75.0), (25.0, 80.0), (0.0, 80.0)],
  'u': [(30.0, 75.0), (50.0, 75.0), (55.0, 80.0), (30.0, 80.0)],
};

/// Die Striche für 1 bis 9, zuerst die Einer, dann Zehner, Hunderter und
/// Tausender.
const _digits = [
  ['b', 'j', 'h', 'g', 'bg', 'd', 'bd', 'dj', 'bdj'],
  ['a', 'i', 'e', 'f', 'af', 'c', 'ac', 'ci', 'aci'],
  ['u', 'm', 'r', 's', 'su', 'o', 'ou', 'mo', 'mou'],
  ['t', 'l', 'q', 'p', 'pt', 'n', 'nt', 'ln', 'lnt'],
];

/// Das Zeichen für [number] (0 bis 9999).
Set<String> cistercianSign(int number) {
  final lit = {_stem};
  var rest = number;
  for (final signs in _digits) {
    if (rest % 10 > 0) lit.addAll(signs[rest % 10 - 1].split(''));
    rest ~/= 10;
  }
  return lit;
}

/// Die Zahl zu einem Zeichen; `null`, wenn eine Ecke keine Ziffer zeigt oder der
/// Stab fehlt.
int? cistercianNumber(Set<String> lit) {
  if (!lit.contains(_stem)) return null;
  var number = 0, place = 1, used = 1;
  for (final signs in _digits) {
    // Das Zeichen mit den meisten Strichen, die alle gesetzt sind.
    var best = 0;
    for (var digit = 1; digit <= 9; digit++) {
      final strokes = signs[digit - 1].split('');
      if (lit.containsAll(strokes) &&
          (best == 0 || strokes.length > signs[best - 1].length)) {
        best = digit;
      }
    }
    if (best > 0) used += signs[best - 1].length;
    number += best * place;
    place *= 10;
  }
  return used == lit.length ? number : null;
}

/// Ohne Stab gibt es kein Zeichen.
Set<String> _tap(Set<String> lit, String name) => name == _stem
    ? (lit.length == 1 && lit.contains(_stem) ? const {} : {...lit, _stem})
    : {...DisplayInput.toggleSegment(lit, name), _stem};

PainterScene _scene(Set<String> lit, {required bool all}) =>
    PainterScene(all ? 55 : 75, 80, armShapes(_arms, lit, all: all));

/// Zeichnung ohne die Striche, die nicht gesetzt sind; rechts bleibt Abstand
/// zum nächsten Zeichen.
PainterScene cistercianScene(Set<String> lit) => _scene(lit, all: false);

final cistercianInput = DisplayInput(
  segments: _arms.keys.toList(),
  scene: (lit) => _scene(lit, all: true),
  tap: _tap,
);
