/// Zeichnung der Telegrafen von Chappe und von Foy und Breguet: ein Balken mit
/// je einem Flügel an beiden Enden. Umrisse aus der alten App.
library;

import '../../src/display_input.dart';
import '../../src/painter_scene.dart';
import 'scene_parts.dart';

const _parts = <String, Outline>{
  '10': [(20, 95), (30, 90), (80, 90), (80, 100), (30, 100)],
  '1l': [(20, 95), (30, 100), (30, 120), (20, 120)],
  '1r': [(20, 95), (30, 90), (30, 70), (20, 70)],
  '1o': [(30, 90), (50, 70), (60, 80), (50, 90)],
  '1u': [(30, 100), (50, 120), (60, 110), (50, 100)],
  '1a': [(20, 95), (0, 80), (10, 70), (20, 80)],
  '1b': [(20, 95), (0, 110), (10, 120), (20, 110)],
  '20': [(40, 40), (50, 40), (90, 80), (80, 90), (40, 50)],
  '2l': [(20, 60), (40, 40), (40, 50), (25, 65)],
  '2r': [(40, 40), (60, 20), (65, 25), (50, 40)],
  '30': [(95, 20), (100, 30), (100, 80), (90, 80), (90, 30)],
  '3l': [(70, 20), (95, 20), (90, 30), (70, 30)],
  '3r': [(95, 20), (120, 20), (120, 30), (100, 30)],
  '3o': [(100, 30), (110, 50), (120, 40), (110, 30)],
  '3u': [(90, 30), (80, 50), (70, 40), (80, 30)],
  '3a': [(80, 0), (90, 20), (80, 20), (70, 10)],
  '3b': [(110, 0), (100, 20), (110, 20), (120, 10)],
  '40': [(100, 80), (140, 40), (150, 40), (150, 50), (110, 90)],
  '4l': [(150, 40), (130, 20), (125, 25), (140, 40)],
  '4r': [(150, 40), (170, 60), (165, 65), (150, 50)],
  '50': [(170, 95), (160, 90), (110, 90), (110, 100), (160, 100)],
  '5l': [(170, 95), (160, 90), (160, 70), (170, 70)],
  '5r': [(170, 95), (170, 120), (160, 120), (160, 100)],
  '5o': [(130, 80), (140, 70), (160, 90), (140, 90)],
  '5u': [(130, 110), (140, 120), (160, 100), (140, 100)],
  '5a': [(190, 80), (180, 70), (170, 80), (170, 95)],
  '5b': [(190, 110), (180, 120), (170, 110), (170, 95)],
  '60': [(100, 110), (110, 100), (150, 140), (150, 150), (140, 150)],
  '6l': [(150, 150), (170, 130), (165, 125), (150, 140)],
  '6r': [(150, 150), (130, 170), (125, 165), (140, 150)],
  '70': [(95, 170), (100, 160), (100, 110), (90, 110), (90, 160)],
  '7l': [(100, 160), (120, 160), (120, 170), (95, 170)],
  '7r': [(95, 170), (70, 170), (70, 160), (90, 160)],
  '7o': [(100, 160), (110, 140), (120, 150), (110, 160)],
  '7u': [(90, 160), (80, 140), (70, 150), (80, 160)],
  '7a': [(80, 170), (90, 170), (80, 190), (70, 180)],
  '7b': [(110, 170), (100, 170), (110, 190), (120, 180)],
  '80': [(80, 100), (90, 110), (50, 150), (40, 150), (40, 140)],
  '8l': [(40, 150), (60, 170), (65, 165), (50, 150)],
  '8r': [(40, 150), (20, 130), (25, 125), (40, 140)],
};

/// Foy und Breguet: Der Balken liegt immer waagerecht.
final _needles = {
  for (final MapEntry(:key, :value) in _parts.entries)
    if (key.startsWith('1') || key.startsWith('5')) key: value,
};

PainterScene _scene(
  Map<String, Outline> parts,
  Set<String> lit, {
  required bool all,
}) => PainterScene(190, 220, [
  const PainterCircle(95, 95, 13, color: mastColor),
  const PainterPolygon([
    ...[(20.0, 210.0), (90.0, 210.0), (90.0, 120.0), (100.0, 120.0)],
    ...[(100.0, 210.0), (170.0, 210.0), (170.0, 220.0), (20.0, 220.0)],
  ], color: mastColor),
  ...armShapes(parts, lit, all: all),
]);

PainterScene chappeScene(Set<String> lit) => _scene(_parts, lit, all: false);

/// Es gibt nur einen Balken und an jedem Ende nur einen Flügel. Ein Tippen auf
/// einen Flügel stellt darum auch den Balken.
Set<String> _tap(Set<String> lit, String part) {
  final end = part[0];
  final other = '${(int.parse(end) + 3) % 8 + 1}';
  final bar = {'${end}0', '${other}0'};
  if (bar.contains(part)) return lit.contains(part) ? const {} : bar;
  if (lit.contains(part)) return lit.difference({part});
  return {
    ...bar,
    part,
    for (final name in lit)
      if (name.startsWith(other)) name,
  };
}

final chappeInput = DisplayInput(
  segments: _parts.keys.toList(),
  scene: (lit) => _scene(_parts, lit, all: true),
  tap: _tap,
  side: 300,
);

final foyBreguetInput = DisplayInput(
  segments: _needles.keys.toList(),
  scene: (lit) => _scene(_needles, lit, all: true),
  tap: _tap,
  side: 300,
);
