/// Bausteine für die Zeichnungen der Telegrafen.
library;

import '../../src/painter_scene.dart';

typedef Outline = List<(double, double)>;

// Masten, Köpfe und Rahmen gehören zum Bild und leuchten nie.
const mastColor = 0xFF9E9E9E;
const frameColor = 0xFF000000;
const invisible = 0x00000000;

PainterTone toneOf(bool on) => on ? PainterTone.active : PainterTone.inactive;

/// Die Arme aus [arms]; ohne [all] nur die gesetzten.
List<PainterShape> armShapes(
  Map<String, Outline> arms,
  Set<String> lit, {
  required bool all,
}) => [
  for (final MapEntry(key: name, value: outline) in arms.entries)
    if (all || lit.contains(name))
      PainterPolygon(outline, id: name, tone: toneOf(lit.contains(name))),
];

Outline rectOutline(double x, double y, double width, double height) => [
  (x, y),
  (x + width, y),
  (x + width, y + height),
  (x, y + height),
];
