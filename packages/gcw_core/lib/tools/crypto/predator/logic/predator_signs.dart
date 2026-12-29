/// Schrift aus dem Film „Predator“: elf Striche, Groß- und Kleinbuchstaben und
/// Ziffern.
library;

import '../../../../domain/optical_telegraphs/display_code.dart';
import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

/// Nach den Bildern der Symboltabelle. Gleich aussehen dort `d` und `B`, `s` und
/// `y`, `t` und `C`.
final predatorCode = DisplayCode(const [
  ('a', 'b f h'),
  ('b', 'b d f h'),
  ('c', 'b'),
  ('d', 'b d f'),
  ('e', 'b h i k'),
  ('f', 'b d f h i k'),
  ('g', 'b f g h i k'),
  ('h', 'b f g h k'),
  ('i', 'b h k'),
  ('j', 'b f h k'),
  ('k', 'i k'),
  ('l', 'g h i k'),
  ('m', 'b d f g i k'),
  ('n', 'b d i k'),
  ('o', 'd f g i'),
  ('p', 'b d f g h k'),
  ('q', 'b d g i k'),
  ('r', 'd h k'),
  ('s', 'd f g h i k'),
  ('t', 'b d f g h'),
  ('u', 'b d f h i'),
  ('v', 'd f g h i'),
  ('w', 'g i'),
  ('x', 'g h'),
  ('y', 'd f g h i k'),
  ('z', 'b d f g h i k'),
  ('A', 'b c f h j'),
  ('B', 'b d f'),
  ('C', 'b d f g h'),
  ('D', 'b d g h'),
  ('E', 'b f g h j'),
  ('F', 'b d f g h j'),
  ('G', 'b c'),
  ('H', 'b f h j'),
  ('I', 'f g h j'),
  ('J', 'b c g h j'),
  ('K', 'b h'),
  ('L', 'b c f g h j'),
  ('M', 'b c f'),
  ('N', 'b c d f'),
  ('O', 'b g h j'),
  ('P', 'b c f g j'),
  ('Q', 'b c d f g h'),
  ('R', 'b c d f j'),
  ('S', 'c d f g h'),
  ('T', 'd f g j'),
  ('U', 'b d j'),
  ('V', 'b c d f h j'),
  ('W', 'b c f g'),
  ('X', 'g j'),
  ('Y', 'd f g h'),
  ('Z', 'b c d f g h j'),
  ('0', 'a b d e f g h'),
  ('1', 'a b d e'),
  ('2', 'a b d e f g'),
  ('3', 'd g'),
  ('4', 'd e f g'),
  ('5', 'a b e g h'),
  ('6', 'e f g h'),
  ('7', 'a b e h'),
  ('8', 'a b d g h'),
  ('9', 'b e f g h'),
]);

const _arms = <String, Outline>{
  'a': [(0.0, 98.0), (50.0, 98.0), (50.0, 113.0), (0.0, 113.0)],
  'b': [(70.0, 0.0), (80.0, 0.0), (80.0, 80.0), (70.0, 80.0)],
  'c': [(90.0, 80.0), (130.0, 40.0), (140.0, 50.0), (100.0, 90.0)],
  'd': [(100.0, 98.0), (150.0, 98.0), (150.0, 113.0), (100.0, 113.0)],
  'e': [(50.0, 120.0), (60.0, 130.0), (20.0, 170.0), (10.0, 160.0)],
  'f': [(90.0, 130.0), (100.0, 120.0), (140.0, 160.0), (130.0, 170.0)],
  'g': [(10.0, 190.0), (20.0, 180.0), (60.0, 220.0), (50.0, 230.0)],
  'h': [(90.0, 220.0), (130.0, 180.0), (140.0, 190.0), (100.0, 230.0)],
  'i': [(50.0, 240.0), (60.0, 240.0), (60.0, 310.0), (50.0, 310.0)],
  'j': [(70.0, 240.0), (80.0, 240.0), (80.0, 310.0), (70.0, 310.0)],
  'k': [(90.0, 240.0), (100.0, 240.0), (100.0, 310.0), (90.0, 310.0)],
};

PainterScene _scene(Set<String> lit, {required bool all}) =>
    PainterScene(all ? 150 : 200, 310, armShapes(_arms, lit, all: all));

/// Zeichnung ohne die Striche, die nicht gesetzt sind; rechts bleibt Abstand
/// zum nächsten Zeichen.
PainterScene predatorScene(Set<String> lit) => _scene(lit, all: false);

final predatorInput = DisplayInput(
  segments: _arms.keys.toList(),
  scene: (lit) => _scene(lit, all: true),
  side: 300,
);
