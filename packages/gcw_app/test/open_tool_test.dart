// Tool→Tool im selben Tab (ADR-0048, NAV-023–026/030): Aktionsknopf, Zurück,
// Systemzurück, Tiefe im Tabs-Sheet. Beispiel: alphabet_values → rotation_rot13.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

final _action = find.byKey(const ValueKey('open_tool.rotation_rot13'));

Future<(AppServices, String)> _start(WidgetTester tester) async {
  final services = inMemoryServices();
  final seed = TabsController(services)
    ..duplicate(await services.loadTool('alphabet_values'), {'input': 'HAL'});
  await pumpApp(tester, services: services, size: const Size(800, 900));
  // Tab über das Sheet öffnen; der Lauf rechnet, dann erscheint der Knopf.
  await tester.tap(find.byKey(const ValueKey('nav.tabs')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('tabs.${seed.tabs.single.id}')));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  return (services, seed.tabs.single.id);
}

Finder _inputText(String text) => find.descendant(
  of: find.byKey(const ValueKey('field:input')),
  matching: find.text(text),
);

/// Die Summen stehen zwischen Ergebnis und Knopf.
Future<void> _tapAction(WidgetTester tester) async {
  await tester.ensureVisible(_action);
  await tester.pumpAndSettle();
  await tester.tap(_action);
}

void main() {
  testWidgets('Aktionsknopf öffnet das Ziel im selben Tab (kein neuer Tab)', (
    tester,
  ) async {
    final (services, id) = await _start(tester);
    expect(_action, findsOneWidget);
    expect(find.text('Open in ROT-13'), findsOneWidget);
    await _tapAction(tester);
    await tester.pumpAndSettle();
    expect(_inputText('HAL'), findsOneWidget); // Werte übernommen
    expect(find.byType(BackButton), findsOneWidget); // Stapel: Zurück da
    await tester.pump(const Duration(milliseconds: 600));
    final index = await services.storage.readStringList('v1/tabs/index');
    expect(index, [id]); // weiterhin genau ein Tab
  });

  testWidgets('Rahmen-Zurück poppt den Stapel, Eltern-Werte bleiben', (
    tester,
  ) async {
    await _start(tester);
    await _tapAction(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_inputText('HAL'), findsOneWidget);
    expect(_action, findsOneWidget); // wieder beim Elterntool, Ergebnis da
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('Systemzurück poppt zuerst den Stapel, dann das Tool', (
    tester,
  ) async {
    await _start(tester);
    await _tapAction(tester);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute(); // Android-Zurück
    await tester.pumpAndSettle();
    expect(_action, findsOneWidget); // eine Ebene zurück
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_action, findsNothing); // Tool verlassen: Startseite
    expect(find.byKey(const ValueKey('nav.start')), findsOneWidget);
  });

  testWidgets('Tabs-Sheet zeigt oberstes Tool und Tiefe', (tester) async {
    final (_, id) = await _start(tester);
    await _tapAction(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav.tabs')));
    await tester.pumpAndSettle();
    final row = find.byKey(ValueKey('tabs.$id'));
    expect(
      find.descendant(of: row, matching: find.text('ROT-13')),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('tabs.depth.$id')), findsOneWidget);
    expect(find.text('Level 2'), findsOneWidget);
  });
}
