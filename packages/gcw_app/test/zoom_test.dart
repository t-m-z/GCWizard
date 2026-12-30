// Vollbild und Zoom für Bilder und Zeichnungen (UI-199, UI-394–397).
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_painter.dart';
import 'package:gcw_app/src/ui_kit/gcw_zoom.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  Matrix4 transform(WidgetTester tester) => tester
      .widget<InteractiveViewer>(find.byType(InteractiveViewer))
      .transformationController!
      .value;

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(_key(key));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<IconButton>(_key(key)).onPressed != null;

  testWidgets('Zeichnungen: antippen, zoomen, einpassen, schließen', (
    tester,
  ) async {
    await pumpTool(tester, 'beghilos', values: {'input': 'ESEL'});
    await run(tester);
    await tester.ensureVisible(_key('zoom.open'));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Enlarge')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('7353'), findsOneWidget);
    await tap(tester, 'zoom.open');
    final sheet = find.byType(GcwPainterSheet);
    expect(
      find.descendant(of: sheet, matching: find.byType(GcwPainter)),
      findsNWidgets(4),
    );
    expect(enabled(tester, 'zoom.out'), isFalse);

    await tap(tester, 'zoom.in');
    expect(transform(tester).getMaxScaleOnAxis(), 2);
    // Die Mitte bleibt stehen.
    final size = tester.getSize(find.byType(InteractiveViewer));
    expect(transform(tester).getTranslation().x, -size.width / 2);
    expect(transform(tester).getTranslation().y, -size.height / 2);
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'zoom.in');
    }
    expect(transform(tester).getMaxScaleOnAxis(), 16);
    expect(enabled(tester, 'zoom.in'), isFalse);

    await tap(tester, 'zoom.reset');
    expect(transform(tester), Matrix4.identity());
    await tap(tester, 'zoom.close');
    expect(find.byType(GcwZoomPanel), findsNothing);
  });

  testWidgets('Mausrad vergrößert', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GcwZoomPanel(locale: 'en', child: SizedBox.expand()),
        ),
      ),
    );
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(find.byType(InteractiveViewer)),
        scrollDelta: const Offset(0, -200),
      ),
    );
    await tester.pumpAndSettle();
    expect(transform(tester).getMaxScaleOnAxis(), greaterThan(1));
  });
}
