/// Bausteine für Zeichnungen aus Segmenten, Armen und Strichen.
library;

import 'dart:math';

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

/// Eine Linie mit der Strichstärke [width].
Outline strokeOutline(
  (double, double) from,
  (double, double) to,
  double width,
) {
  final dx = to.$1 - from.$1, dy = to.$2 - from.$2;
  final scale = width / 2 / sqrt(dx * dx + dy * dy);
  final nx = -dy * scale, ny = dx * scale;
  return [
    (from.$1 + nx, from.$2 + ny),
    (to.$1 + nx, to.$2 + ny),
    (to.$1 - nx, to.$2 - ny),
    (from.$1 - nx, from.$2 - ny),
  ];
}

/// Ein Kreis als Linie mit der Strichstärke [width].
Outline ringOutline(double x, double y, double radius, double width) {
  const steps = 60;
  (double, double) at(double radius, int step) {
    final angle = 2 * pi * step / steps;
    return (x + radius * cos(angle), y + radius * sin(angle));
  }

  return [
    for (var i = 0; i <= steps; i++) at(radius + width / 2, i),
    for (var i = steps; i >= 0; i--) at(radius - width / 2, i),
  ];
}

/// Viele kleine Zeichnungen gleicher Größe als eine, [columns] nebeneinander.
/// Mit [down] stehen je so viele untereinander, dann folgt die nächste Spalte.
PainterScene tiledScene(
  List<PainterScene> scenes, {
  required int columns,
  double gap = 0,
  double lineGap = 0,
  int? down,
}) {
  final width = scenes.map((scene) => scene.width).reduce(max),
      height = scenes.map((scene) => scene.height).reduce(max);
  final rows = down ?? (scenes.length / columns).ceil();
  return PainterScene(
    columns * (width + gap) - gap,
    rows * (height + lineGap) - lineGap,
    [
      for (final (i, scene) in scenes.indexed)
        for (final shape in scene.shapes)
          _shifted(
            shape,
            (down == null ? i % columns : i ~/ down) * (width + gap),
            (down == null ? i ~/ columns : i % down) * (height + lineGap),
          ),
    ],
  );
}

PainterShape _shifted(PainterShape shape, double dx, double dy) =>
    switch (shape) {
      PainterPolygon(:final points) => PainterPolygon(
        [for (final (x, y) in points) (x + dx, y + dy)],
        tone: shape.tone,
        color: shape.color,
      ),
      PainterCircle(:final x, :final y, :final radius) => PainterCircle(
        x + dx,
        y + dy,
        radius,
        tone: shape.tone,
        color: shape.color,
      ),
      PainterText(
        :final x,
        :final y,
        :final text,
        :final size,
        :final turned,
      ) =>
        PainterText(
          x + dx,
          y + dy,
          text,
          size: size,
          turned: turned,
          tone: shape.tone,
          color: shape.color,
        ),
    };
