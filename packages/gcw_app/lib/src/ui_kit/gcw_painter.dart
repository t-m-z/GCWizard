/// `GcwPainter`: zeichnet eine `PainterScene` des Kerns (COMP-012, ADR-0015).
///
/// Das Widget kennt nur Formen und Rollen, kein Tool. Es behält das
/// Seitenverhältnis der Szene, füllt die verfügbare Breite und meldet Treffer
/// mit dem Namen der Form. Zoom und PNG-Export (UI-403) fehlen noch.
library;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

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

final class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.onTap);

  final PainterScene scene;
  final ValueChanged<String>? onTap;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / scene.width;
    for (final shape in scene.shapes) {
      final paint = Paint()
        ..color = switch (shape.tone) {
          PainterTone.active => _activeColor,
          PainterTone.inactive => _inactiveColor,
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
      }
    }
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
