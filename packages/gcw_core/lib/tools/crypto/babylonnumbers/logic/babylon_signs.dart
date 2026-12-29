/// Keilschriftziffern der Babylonier: Winkelhaken für zehn, Keile für eins.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/number_signs.dart';

const _tens = {
  'a': (30.0, 40.0),
  'b': (60.0, 20.0),
  'c': (60.0, 60.0),
  'd': (90.0, 0.0),
  'e': (90.0, 40.0),
};

const _ones = {
  'f': (110.0, 10.0),
  'g': (140.0, 10.0),
  'h': (170.0, 10.0),
  'i': (110.0, 40.0),
  'j': (140.0, 40.0),
  'k': (170.0, 40.0),
  'l': (110.0, 70.0),
  'm': (140.0, 70.0),
  'n': (170.0, 70.0),
};

const _stroke = 3.0;

PainterScene _scene(Set<String> lit) {
  final shapes = <PainterShape>[];
  void sign(
    String name,
    List<((double, double), (double, double))> strokes,
    Outline zone,
  ) {
    final tone = toneOf(lit.contains(name));
    for (final (from, to) in strokes) {
      shapes.add(PainterPolygon(strokeOutline(from, to, _stroke), tone: tone));
    }
    shapes.add(PainterPolygon(zone, id: name, color: invisible));
  }

  for (final MapEntry(key: name, value: (x, y)) in _tens.entries) {
    sign(name, [
      ((x, y), (x - 20, y + 20)),
      ((x - 20, y + 20), (x, y + 40)),
      ((x - 5, y + 5), (x - 5, y + 35)),
    ], rectOutline(x - 22, y, 24, 40));
  }
  for (final MapEntry(key: name, value: (x, y)) in _ones.entries) {
    sign(name, [
      ((x, y), (x + 10, y + 10)),
      ((x + 10, y + 10), (x + 20, y)),
      ((x, y), (x + 20, y)),
      ((x + 10, y + 10), (x + 10, y + 20)),
    ], rectOutline(x - 5, y - 5, 30, 30));
  }
  return PainterScene(200, 100, shapes);
}

final NumberSigns babylonSigns = (
  base: 60,
  input: DisplayInput(
    segments: [..._tens.keys, ..._ones.keys],
    scene: _scene,
    side: 280,
  ),
  scene: _scene,
  signOf: (digit) => {
    ...firstSegments('abcde', digit ~/ 10),
    ...firstSegments('fghijklmn', digit % 10),
  },
  valueOf: (lit) =>
      lit.where(_tens.containsKey).length * 10 +
      lit.where(_ones.containsKey).length,
);
