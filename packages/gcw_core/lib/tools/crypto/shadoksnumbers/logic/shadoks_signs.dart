/// Zahlzeichen der Schadoks: Kreis für null, sonst ein bis drei Striche.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/number_signs.dart';

const _circle = 'a';

const _lines = {
  'b': ((80.0, 20.0), (80.0, 80.0)),
  'c': ((80.0, 80.0), (20.0, 80.0)),
  'd': ((20.0, 80.0), (80.0, 20.0)),
};

PainterScene _scene(Set<String> lit, {required bool all}) =>
    PainterScene(100, 100, [
      if (all || lit.contains(_circle))
        PainterPolygon(
          ringOutline(50, 50, 45, 5),
          tone: toneOf(lit.contains(_circle)),
        ),
      if (all) const PainterCircle(50, 50, 50, id: _circle, color: invisible),
      for (final MapEntry(key: name, value: (from, to)) in _lines.entries)
        if (all || lit.contains(name)) ...[
          PainterPolygon(
            strokeOutline(from, to, 5),
            tone: toneOf(lit.contains(name)),
          ),
          if (all)
            PainterPolygon(
              strokeOutline(from, to, 14),
              id: name,
              color: invisible,
            ),
        ],
    ]);

/// Kreis und Striche schließen sich aus.
Set<String> _tap(Set<String> lit, String name) => name == _circle
    ? {_circle}
    : DisplayInput.toggleSegment(lit.difference({_circle}), name);

final NumberSigns shadoksSigns = (
  base: 4,
  input: DisplayInput(
    segments: [_circle, ..._lines.keys],
    scene: (lit) => _scene(lit, all: true),
    tap: _tap,
    side: 180,
  ),
  scene: (lit) => _scene(lit, all: false),
  signOf: (digit) =>
      digit == 0 ? {_circle} : firstSegments('bcd', digit).toSet(),
  valueOf: (lit) => lit.where(_lines.containsKey).length,
);

/// Die Ziffern, wie sie die Schadoks aussprechen.
String shadoksWords(List<int> digits) =>
    digits.map((digit) => const ['GA', 'BU', 'ZO', 'MEU'][digit]).join();
