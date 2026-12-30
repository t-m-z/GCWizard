/// Zeichnen im Skript: Befehle wie `LINE` und `CIRCLE` werden zu Formen.
library;

import 'dart:math';

import '../../src/painter_scene.dart';
import 'values.dart';

typedef _Point = (double, double);

final class ScriptDrawing {
  static const width = 1920.0, height = 1080.0;
  static const _maxShapes = 50000;

  final _shapes = <PainterShape>[];

  /// Zeigt das Ergebnis die Zeichnung?
  bool visible = false;

  // Die alte App begann mit Weiß auf Weiß.
  int color = 0xFF000000;
  double stroke = 1;
  bool fill = true;

  void clear() {
    _shapes.clear();
    color = 0xFF000000;
    stroke = 1;
    fill = true;
  }

  PainterScene get scene => PainterScene(width, height, [
    const PainterPolygon([
      (0, 0),
      (width, 0),
      (width, height),
      (0, height),
    ], color: 0xFFFFFFFF),
    ..._shapes,
  ]);

  void _add(PainterShape shape) {
    if (_shapes.length >= _maxShapes) throw ScriptError.tooLarge;
    _shapes.add(shape);
  }

  void line(double x1, double y1, double x2, double y2) {
    final length = sqrt(pow(x2 - x1, 2) + pow(y2 - y1, 2));
    if (length == 0) return dot(x1, y1);
    final dx = (x2 - x1) / length * stroke / 2;
    final dy = (y2 - y1) / length * stroke / 2;
    _add(
      PainterPolygon([
        (x1 - dy, y1 + dx),
        (x2 - dy, y2 + dx),
        (x2 + dy, y2 - dx),
        (x1 + dy, y1 - dx),
      ], color: color),
    );
  }

  void dot(double x, double y) {
    final half = stroke / 2;
    _add(
      PainterPolygon(
        _box(x - half, y - half, x + half, y + half),
        color: color,
      ),
    );
  }

  void box(double x1, double y1, double x2, double y2) {
    final (left, right) = (min(x1, x2), max(x1, x2));
    final (top, bottom) = (min(y1, y2), max(y1, y2));
    final half = stroke / 2;
    if (fill) {
      _add(PainterPolygon(_box(left, top, right, bottom), color: color));
    } else {
      _ring(
        _box(left - half, top - half, right + half, bottom + half),
        right - left > stroke && bottom - top > stroke
            ? _box(left + half, top + half, right - half, bottom - half)
            : const [],
        closed: true,
      );
    }
  }

  void oval(double x1, double y1, double x2, double y2) => _ellipse(
    (x1 + x2) / 2,
    (y1 + y2) / 2,
    (x2 - x1).abs() / 2,
    (y2 - y1).abs() / 2,
    0,
    2 * pi,
  );

  void circle(double x, double y, double radius) => fill
      ? _add(PainterCircle(x, y, radius.abs(), color: color))
      : _ellipse(x, y, radius.abs(), radius.abs(), 0, 2 * pi);

  /// Bogen ab dem Winkel [start] über [sweep], im Bogenmaß und im
  /// Uhrzeigersinn. Gefüllt reicht er bis zur Sehne.
  void arc(double x, double y, double radius, double start, double sweep) {
    if (!start.isFinite || !sweep.isFinite) throw ScriptError.range;
    _ellipse(
      x,
      y,
      radius.abs(),
      radius.abs(),
      start,
      sweep.clamp(-2 * pi, 2 * pi),
    );
  }

  /// [x] und [y] sind die Ecke links oben.
  void text(String text, double x, double y, double size) {
    if (text.isEmpty || size <= 0) return;
    // Zeichnungen stehen in Festbreite: Ein Zeichen ist 0,6-mal so breit.
    _add(
      PainterText(
        x + text.length * size * 0.3,
        y + size / 2,
        text,
        size: size,
        color: color,
      ),
    );
  }

  void _ellipse(
    double x,
    double y,
    double rx,
    double ry,
    double start,
    double sweep,
  ) {
    final steps = (max(rx, ry) / 3).clamp(12, 90).ceil();
    List<_Point> points(double grow) => [
      for (var i = 0; i <= steps; i++)
        (
          x + max(rx + grow, 0) * cos(start + sweep * i / steps),
          y + max(ry + grow, 0) * sin(start + sweep * i / steps),
        ),
    ];
    if (fill) {
      _add(PainterPolygon(points(0), color: color));
    } else {
      _ring(points(stroke / 2), points(-stroke / 2), closed: false);
    }
  }

  /// Die Fläche zwischen zwei Linienzügen mit gleicher Richtung.
  void _ring(List<_Point> outer, List<_Point> inner, {required bool closed}) =>
      _add(
        PainterPolygon([
          ...outer,
          if (closed) outer.first,
          if (closed && inner.isNotEmpty) inner.first,
          ...inner.reversed,
        ], color: color),
      );

  static List<_Point> _box(double x1, double y1, double x2, double y2) => [
    (x1, y1),
    (x2, y1),
    (x2, y2),
    (x1, y2),
  ];
}
