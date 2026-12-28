// Anzeigewert und Kopierwert in der Ergebnisanzeige (ADR-0046, OUT-003):
// der Bildschirm zeigt `display`, der Kopierknopf liefert `copy`.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/result_view.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  testWidgets('NumberOutput: zeigt 212, kopiert den exakten Wert', (
    tester,
  ) async {
    final services = inMemoryServices();
    final system = mockSystemClipboard(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GcwResultView(
            saveFile: (_) async => false,
            locale: 'en',
            output: const NumberOutput(212.00000000000003),
            clipboard: services.clipboard,
          ),
        ),
      ),
    );
    expect(find.text('212'), findsOneWidget);
    expect(find.text('212.00000000000003'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('gcw_copy')));
    await tester.pumpAndSettle();
    expect(system(), '212.00000000000003');
    expect((await services.clipboard.load()).first.text, '212.00000000000003');
  });

  testWidgets('TextOutput mit abweichendem display: Anzeige ≠ Kopie', (
    tester,
  ) async {
    final services = inMemoryServices();
    mockSystemClipboard(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GcwResultView(
            saveFile: (_) async => false,
            locale: 'en',
            output: const TextOutput('0.5', display: '½'),
            clipboard: services.clipboard,
          ),
        ),
      ),
    );
    expect(find.text('½'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gcw_copy')));
    await tester.pumpAndSettle();
    expect((await services.clipboard.load()).first.text, '0.5');
  });
}
