// „Beim Start“, „Tabs wiederherstellen“ (STATE-036) und „Verlauf speichern“
// (ui:APP-168, ui:ST-69).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/start_settings.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Beendet die App und startet sie mit demselben Speicher neu.
Future<AppServices> _restart(WidgetTester tester, AppServices old) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
  return pumpApp(tester, services: inMemoryServices(storage: old.storage));
}

void main() {
  testWidgets('Zuletzt besuchte Seite; danach führt / zur Startseite', (
    tester,
  ) async {
    var services = await pumpApp(tester);
    await visit(tester, '/settings');
    await _tap(tester, _key('settings.start_page'));
    await _tap(tester, find.text('Last visited page').last);
    await visit(tester, '/category/games');

    services = await _restart(tester, services);
    expect(locationOf(tester), '/tools');
    await visit(tester, '/');
    expect(locationOf(tester), '/');

    services = await _restart(tester, services);
    expect(locationOf(tester), '/');
  });

  testWidgets('Feste Seite; ein Link geht vor', (tester) async {
    final services = inMemoryServices();
    await const StartSettings(page: StartAt.favorites).save(services.storage);
    await pumpApp(tester, services: services);
    expect(locationOf(tester), '/favorites');
    await visit(tester, '/tool/base64');
    expect(locationOf(tester), '/tool/base64');
  });

  testWidgets('Ohne Wiederherstellen beginnt die App ohne Tabs', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    final seed = TabsController(services);
    seed.duplicate(await services.loadTool('base64'), {'input': 'x'});
    seed.dispose();
    await visit(tester, '/settings');
    await _tap(tester, _key('settings.restore_tabs'));

    final next = await _restart(tester, services);
    expect(
      (await next.storage.keys()).where((k) => k.startsWith('v1/tabs/')),
      isEmpty,
    );
  });

  testWidgets('Verlauf aus: nur noch Zähler, Vorhandenes auf Wunsch weg', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    Future<void> use(String text) async {
      await visit(tester, '/tool/base64');
      await enter(tester, 'input', text);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await visit(tester, '/settings');
    }

    await use('a');
    final toggle = _key('settings.save_history');
    await _tap(tester, toggle);
    await _tap(tester, find.text('Keep'));
    expect(await services.history.load(), hasLength(1));

    await use('b');
    expect(await services.history.load(), hasLength(1));
    expect(await services.usage.load(), {'base64': 2});

    await _tap(tester, toggle);
    await _tap(tester, toggle);
    await _tap(tester, _key('dialog.confirm'));
    expect(await services.history.load(), isEmpty);
  });
}
