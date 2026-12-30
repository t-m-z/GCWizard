// Favoriten, Zähler, „Zuletzt“ und Verlauf je Mitglied einer Familie
// (STATE-031): unter `<familie>/<mitglied>`.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/profile.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_app/src/tool_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

/// Rechnet einmal mit ROT-5 und verlässt das Tool.
Future<AppServices> _useRot5(WidgetTester tester) async {
  final services = await pumpApp(tester);
  await visit(tester, '/tool/rotation/rot5');
  await enter(tester, 'input', '123');
  await tester.pumpAndSettle(const Duration(seconds: 1));
  await visit(tester, '/');
  await tester.pumpAndSettle();
  return services;
}

void main() {
  testWidgets('Der Stern gilt dem gewählten Mitglied, sonst der Familie', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    await visit(tester, '/tool/rotation');
    await tester.tap(find.text('ROT-5 (digits)'));
    await tester.pump();
    await tester.pump();
    await tester.tap(_key('favorite'));
    await tester.pumpAndSettle();
    expect(services.favorites.ids, ['rotation/rot5']);

    // Zurück zur Auswahl: leerer Stern.
    await tester.tap(
      find.descendant(
        of: find.byType(ToolPage),
        matching: find.byTooltip('Back'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: _key('favorite'),
        matching: find.byIcon(Icons.star_outline),
      ),
      findsOneWidget,
    );

    await visit(tester, '/favorites');
    expect(find.textContaining(' · ROT-5'), findsOneWidget);
    await tester.tap(_key('tool.rotation.rot5'));
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/tool/rotation/rot5');
    expect(_key('field:input'), findsOneWidget);
  });

  testWidgets('Zähler, Startseite und Verlauf nennen das Mitglied', (
    tester,
  ) async {
    final services = await _useRot5(tester);
    expect(await services.usage.load(), {'rotation/rot5': 1});
    expect((await services.history.load()).single.toolId, 'rotation/rot5');

    await services.profile.setProfile(Profile.expert);
    await tester.pumpAndSettle();
    // „Zuletzt benutzt“ setzt den letzten Stand fort.
    await tester.tap(_key('resume.rotation.rot5'));
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/tool/rotation/rot5?_resume=1');
    expect(find.text('123'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    expect(find.textContaining(' · ROT-5'), findsWidgets);
  });

  testWidgets('Suche: Stand und Menü gehören zum Mitglied', (tester) async {
    final services = await _useRot5(tester);
    await visit(tester, '/search');
    await tester.enterText(_key('search'), 'rot');
    await tester.pumpAndSettle();
    expect(_key('resume.rotation.rot5'), findsOneWidget);
    expect(_key('resume.rotation.rot18'), findsNothing);
    // Die Familie setzt mit dem zuletzt benutzten Mitglied fort.
    expect(_key('resume.rotation'), findsOneWidget);

    final row = _key('tool.rotation.rot18');
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.longPress(row);
    await tester.pumpAndSettle();
    await tester.tap(_key('tool.menu.favorite'));
    await tester.pumpAndSettle();
    expect(services.favorites.ids, ['rotation/rot18']);
  });

  test('Eine alte Vorschau meldet sich ab, ohne die neue zu ändern', () async {
    final services = inMemoryServices();
    final tabs = TabsController(services);
    addTearDown(tabs.dispose);
    tabs.open(await services.loadTool('rotation'), initial: {'member': 'rot5'});
    final old = tabs.preview!.id;
    tabs
      ..open(await services.loadTool('base64'), initial: {'input': 'neu'})
      ..snapshotTab(old, {'member': 'rot5', 'input': 'alt'});
    expect(tabs.preview!.values, {'input': 'neu'});
  });
}
