// Zeichnung als Daten: Trefferzonen und Segmentzustände (COMP-012, COMP-018).
import 'package:gcw_core/domain/segment_display/segment_display.dart';
import 'package:gcw_core/domain/segment_display/segment_scene.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  group('PainterScene.hitTest', () {
    const square = [(0.0, 0.0), (10.0, 0.0), (10.0, 10.0), (0.0, 10.0)];

    test('trifft Vieleck und Kreis, daneben nichts', () {
      const scene = PainterScene(30, 10, [
        PainterPolygon(square, id: 'square'),
        PainterCircle(20, 5, 4, id: 'circle'),
      ]);
      expect(scene.hitTest(5, 5), 'square');
      expect(scene.hitTest(20, 8), 'circle');
      expect(scene.hitTest(23.5, 8.5), isNull); // Ecke neben dem Kreis
      expect(scene.hitTest(12, 5), isNull);
      expect(scene.hitTest(-1, 5), isNull);
    });

    test('oberste Form gewinnt, Formen ohne Namen zählen nicht', () {
      const scene = PainterScene(10, 10, [
        PainterPolygon(square, id: 'below'),
        PainterCircle(5, 5, 2, id: 'above'),
        PainterPolygon(square),
      ]);
      expect(scene.hitTest(5, 5), 'above');
      expect(scene.hitTest(1, 1), 'below');
    });

    test('leere Szene', () {
      expect(const PainterScene(1, 1, []).hitTest(0, 0), isNull);
    });
  });

  group('segmentDisplayScene', () {
    for (final type in SegmentDisplayType.values) {
      test('${type.name}: jedes Segment ist einzeln treffbar', () {
        final scene = segmentDisplayScene(type, const []);
        final expected = switch (type.base) {
          SegmentDisplayType.seven => 8,
          SegmentDisplayType.sixteen => 17,
          _ => 15,
        };
        final hits = <String>{
          for (var x = 0.0; x < scene.width; x++)
            for (var y = 0.0; y < scene.height; y++) ?scene.hitTest(x, y),
        };
        expect(hits, {for (final shape in scene.shapes) shape.id});
        expect(hits, hasLength(expected));
      });
    }

    test('genau die genannten Segmente leuchten', () {
      final display = encodeSegment(
        '4.',
        SegmentDisplayType.sixteen,
      ).displays.single;
      final scene = segmentDisplayScene(SegmentDisplayType.sixteen, display);
      expect({
        for (final shape in scene.shapes)
          if (shape.tone == PainterTone.active) shape.id,
      }, display.toSet());
    });
  });
}
