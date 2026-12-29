/// Zahlzeichen der Maya: Punkte für eins, Balken für fünf.
library;

import '../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../src/display_input.dart';
import '../../../src/painter_scene.dart';
import 'number_signs.dart';

/// Balken `a` bis `c` von unten, Punkte `d` bis `g` von links.
const _bars = {'a': 73.0, 'b': 53.0, 'c': 33.0};
const _dots = {'d': 10.5, 'e': 28.5, 'f': 46.5, 'g': 64.5};

PainterScene _scene(Set<String> lit) => PainterScene(76, 90, [
  for (final MapEntry(key: name, value: y) in _bars.entries)
    PainterPolygon(
      rectOutline(1, y, 74, 12),
      id: name,
      tone: toneOf(lit.contains(name)),
    ),
  for (final MapEntry(key: name, value: x) in _dots.entries)
    PainterCircle(x, 18.2, 6.8, id: name, tone: toneOf(lit.contains(name))),
]);

final NumberSigns mayaSigns = (
  base: 20,
  input: DisplayInput(
    segments: [..._bars.keys, ..._dots.keys],
    scene: _scene,
    side: 200,
  ),
  scene: _scene,
  signOf: (digit) => {
    ...firstSegments('cba', digit ~/ 5),
    ...firstSegments('defg', digit % 5),
  },
  valueOf: (lit) =>
      lit.where(_bars.containsKey).length * 5 +
      lit.where(_dots.containsKey).length,
);
