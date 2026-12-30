/// `GcwPainter`: zeichnet eine `PainterScene` des Kerns (COMP-012, ADR-0015).
///
/// Das Widget kennt nur Formen und Rollen, kein Tool. Es behält das
/// Seitenverhältnis der Szene, füllt die verfügbare Breite und meldet Treffer
/// mit dem Namen der Form. Zoom (UI-403): `gcw_zoom.dart`.
/// [scenesToPng] macht aus denselben Szenen ein Bild zum Speichern.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import '../tokens.dart';

// Datenfarben wie in der alten App: Leuchtet ein Segment, ist es in jedem Theme
// rot. Sie sind Teil der Zeichnung, nicht des Designs.
// GCW-DATA-COLOR
const _activeColor = Color(0xFFF44336);
// GCW-DATA-COLOR
const _inactiveColor = Color(0xFF505050);

class GcwPainter extends StatelessWidget {
  const GcwPainter({
    super.key,
    required this.scene,
    required this.semanticLabel,
    this.onTap,
  });

  final PainterScene scene;

  /// Beschreibung für Screenreader; ein Bild ist für sie sonst leer.
  final String semanticLabel;

  /// Bekommt den Namen der angetippten Form. Ohne Rückruf ist die Zeichnung
  /// reine Anzeige.
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final paint = CustomPaint(
      painter: _ScenePainter(scene, onTap),
      size: Size.infinite,
    );
    return Semantics(
      container: true,
      explicitChildNodes: onTap != null,
      image: onTap == null,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: scene.width / scene.height,
        child: onTap == null
            ? paint
            : LayoutBuilder(
                builder: (context, constraints) => GestureDetector(
                  excludeFromSemantics: true, // je Form ein eigener Knoten
                  onTapUp: (details) {
                    final scale = constraints.maxWidth / scene.width;
                    final id = scene.hitTest(
                      details.localPosition.dx / scale,
                      details.localPosition.dy / scale,
                    );
                    if (id != null) onTap!(id);
                  },
                  child: paint,
                ),
              ),
      ),
    );
  }
}

/// Breite einer Zeichnung in einer Reihe und im gespeicherten Bild.
const _rowWidth = 56.0, _pngWidth = 200.0;

/// Dasselbe für große Zeichnungen, längste Seite.
const _largeSide = 480.0, _largePngSide = 1600.0;

double _widthFor(PainterScene scene, double side) =>
    side * math.min(1, scene.width / scene.height);

/// Mehrere Zeichnungen nebeneinander, mit Umbruch. Für Screenreader ist die
/// Reihe **ein** Bild mit [description].
class GcwPainterRow extends StatelessWidget {
  const GcwPainterRow({
    super.key,
    required this.scenes,
    required this.description,
    this.large = false,
  });

  final List<PainterScene> scenes;
  final String description;

  /// Jede Zeichnung so breit wie möglich.
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: description,
    excludeSemantics: true,
    child: Wrap(
      spacing: GcwMetrics.space8,
      runSpacing: GcwMetrics.space8,
      children: [
        for (final scene in scenes)
          SizedBox(
            width: large ? _widthFor(scene, _largeSide) : _rowWidth,
            child: GcwPainter(scene: scene, semanticLabel: ''),
          ),
      ],
    ),
  );
}

/// Alle Zeichnungen so groß, wie sie zusammen auf die Fläche passen.
class GcwPainterSheet extends StatelessWidget {
  const GcwPainterSheet({
    super.key,
    required this.scenes,
    required this.description,
  });

  final List<PainterScene> scenes;
  final String description;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scene = scenes.first;
      // So viele Spalten, dass das Raster etwa die Form der Fläche hat.
      final shape =
          constraints.maxWidth /
          constraints.maxHeight *
          scene.height /
          scene.width;
      final columns = math
          .sqrt(scenes.length * shape)
          .ceil()
          .clamp(1, scenes.length);
      const side = 200.0, gap = side / 7;
      return Semantics(
        container: true,
        image: true,
        label: description,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: FittedBox(
            child: SizedBox(
              width: columns * (side + gap) - gap,
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final scene in scenes)
                    SizedBox(
                      width: side,
                      child: GcwPainter(scene: scene, semanticLabel: ''),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Malt [scenes] mit höchstens [columns] je Reihe auf weißen Grund.
Future<Uint8List> scenesToPng(
  List<PainterScene> scenes, {
  int columns = 10,
  bool large = false,
}) async {
  // Untereinander, sonst wie in der Anzeige.
  if (large) columns = 1;
  final sceneWidth = large
      ? scenes.map((s) => _widthFor(s, _largePngSide)).reduce(math.max)
      : _pngWidth;
  final gap = large ? 0.0 : sceneWidth / 7;
  double heightOf(PainterScene s) => s.height * sceneWidth / s.width;
  final perRow = math.min(columns, scenes.length);
  final rowHeight = scenes.map(heightOf).reduce(math.max);
  final rows = (scenes.length / perRow).ceil();
  final width = gap + perRow * (sceneWidth + gap);
  final height = gap + rows * (rowHeight + gap);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
  for (final (i, scene) in scenes.indexed) {
    canvas
      ..save()
      ..translate(
        gap + i % perRow * (sceneWidth + gap),
        gap + i ~/ perRow * (rowHeight + gap),
      );
    _ScenePainter(scene, null).paint(canvas, Size(sceneWidth, heightOf(scene)));
    canvas.restore();
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.ceil(), height.ceil());
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

final class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.onTap);

  final PainterScene scene;
  final ValueChanged<String>? onTap;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / scene.width;
    for (final shape in scene.shapes) {
      final paint = Paint()
        ..color = switch (shape) {
          PainterShape(:final color?) => Color(color),
          PainterShape(tone: PainterTone.active) => _activeColor,
          PainterShape(tone: PainterTone.inactive) => _inactiveColor,
        };
      switch (shape) {
        case PainterPolygon(:final points):
          canvas.drawPath(
            Path()..addPolygon([
              for (final (x, y) in points) Offset(x * scale, y * scale),
            ], true),
            paint,
          );
        case PainterCircle(:final x, :final y, :final radius):
          canvas.drawCircle(
            Offset(x * scale, y * scale),
            radius * scale,
            paint,
          );
        case PainterText():
          _drawText(canvas, shape, paint.color, scale);
      }
    }
  }

  void _drawText(Canvas canvas, PainterText shape, Color color, double scale) {
    final painter = TextPainter(
      text: TextSpan(
        text: shape.text,
        style: TextStyle(
          color: color,
          fontFamily: kMonoFont,
          fontFamilyFallback: kFontFallback,
          fontSize: shape.size * scale,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(shape.x * scale, shape.y * scale);
    if (shape.turned) canvas.rotate(math.pi);
    if (shape.vertical) canvas.rotate(-math.pi / 2);
    painter
      ..paint(canvas, Offset(-painter.width / 2, -painter.height / 2))
      ..dispose();
    canvas.restore();
  }

  /// Je antippbarer Form ein Knoten: Name, an oder aus, auslösbar.
  @override
  SemanticsBuilderCallback? get semanticsBuilder {
    final onTap = this.onTap;
    if (onTap == null) return null;
    return (size) => [
      for (final shape in scene.shapes)
        if (shape.id case final id?)
          CustomPainterSemantics(
            key: ValueKey(id),
            rect: _bounds(shape, size.width / scene.width),
            properties: SemanticsProperties(
              label: id,
              button: true,
              toggled: shape.tone == PainterTone.active,
              textDirection: TextDirection.ltr,
              onTap: () => onTap(id),
            ),
          ),
    ];
  }

  Rect _bounds(PainterShape shape, double scale) => switch (shape) {
    PainterCircle(:final x, :final y, :final radius) => Rect.fromCircle(
      center: Offset(x * scale, y * scale),
      radius: radius * scale,
    ),
    PainterText(:final x, :final y) => Rect.fromCircle(
      center: Offset(x * scale, y * scale),
      radius: 0,
    ),
    PainterPolygon(:final points) =>
      (Path()..addPolygon([
            for (final (x, y) in points) Offset(x * scale, y * scale),
          ], true))
          .getBounds(),
  };

  @override
  bool shouldRepaint(_ScenePainter old) => old.scene != scene;

  @override
  bool shouldRebuildSemantics(_ScenePainter old) =>
      old.scene != scene || old.onTap != onTap;
}
