// `GcwPainter`: Seitenverhältnis, Treffer und Screenreader (COMP-012, COMP-018).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_painter.dart';
import 'package:gcw_core/domain/segment_display/segment_display.dart';
import 'package:gcw_core/domain/segment_display/segment_scene.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final scene = segmentDisplayScene(SegmentDisplayType.seven, ['a', 'dp']);

  Future<void> pump(WidgetTester tester, {ValueChanged<String>? onTap}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 153, // doppeltes Maß der Szene
              child: GcwPainter(
                scene: scene,
                semanticLabel: 'Display',
                onTap: onTap,
              ),
            ),
          ),
        ),
      );

  testWidgets('behält das Seitenverhältnis der Szene', (tester) async {
    await pump(tester);
    expect(tester.getSize(find.byType(GcwPainter)), const Size(153, 198));
  });

  testWidgets('Text steht mittig auf seinem Punkt, auch auf dem Kopf', (
    tester,
  ) async {
    const scene = PainterScene(100, 100, [
      PainterText(50, 50, 'M', size: 40, color: 0xFF000000),
    ]);
    for (final shown in [scene, scene.upsideDown()]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            child: SizedBox(
              width: 100,
              child: GcwPainter(scene: shown, semanticLabel: 'M'),
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(GcwPainter),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..translate(x: 50.0, y: 50.0)
          ..paragraph(offset: const Offset(-20, -20)),
      );
    }
  });

  testWidgets('große Zeichnung nutzt die Breite, wird aber nicht zu hoch', (
    tester,
  ) async {
    Future<Size> sizeOf(PainterScene scene, {required bool large}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            child: SizedBox(
              width: 300,
              child: GcwPainterRow(
                scenes: [scene],
                description: 'Bild',
                large: large,
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(GcwPainter));
    }

    const wide = PainterScene(30, 10, []), high = PainterScene(10, 48, []);
    expect(
      await sizeOf(wide, large: false),
      within(distance: .1, from: const Size(56, 56 / 3)),
    );
    expect(await sizeOf(wide, large: true), const Size(300, 100));
    expect(await sizeOf(high, large: true), const Size(100, 480));
  });

  testWidgets('meldet die Form unter dem Finger, daneben nichts', (
    tester,
  ) async {
    final taps = <String>[];
    await pump(tester, onTap: taps.add);
    final origin = tester.getTopLeft(find.byType(GcwPainter));
    await tester.tapAt(origin + const Offset(62, 8)); // Mitte von `a`
    await tester.tapAt(origin + const Offset(62, 98)); // Mitte von `g`
    await tester.tapAt(origin + const Offset(62, 50)); // Loch dazwischen
    await tester.tapAt(origin + const Offset(144, 188)); // Punkt
    expect(taps, ['a', 'g', 'dp']);
  });

  testWidgets('Screenreader: jede Form ein Schalter', (tester) async {
    final semantics = tester.ensureSemantics();
    final taps = <String>[];
    await pump(tester, onTap: taps.add);
    expect(find.bySemanticsLabel('Display'), findsOneWidget);
    expect(
      find.semantics.byLabel('a').evaluate().single,
      isSemantics(label: 'a', isButton: true, isToggled: true),
    );
    expect(
      find.semantics.byLabel('b').evaluate().single,
      isSemantics(label: 'b', isButton: true, isToggled: false),
    );
    tester.semantics.tap(find.semantics.byLabel('b'));
    expect(taps, ['b']);
    semantics.dispose();
  });

  testWidgets('ohne Rückruf ein Bild mit Beschreibung', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Display')),
      isSemantics(label: 'Display', isImage: true),
    );
    expect(find.bySemanticsLabel('a'), findsNothing);
    semantics.dispose();
  });
}
