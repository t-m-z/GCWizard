// „Alle Daten löschen“ (STATE-021).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/prefs_key_value_store.dart';
import 'package:gcw_app/src/profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  testWidgets('Zähler löschen fragt nach; Abbrechen ändert nichts (APP-168)', (
    tester,
  ) async {
    final services = inMemoryServices();
    await services.usage.increment('base64');
    await pumpApp(tester, services: services, size: const Size(500, 3000));
    await visit(tester, '/settings');
    for (final (button, left) in [
      (find.text('Cancel'), {'base64': 1}),
      (find.byKey(const ValueKey('dialog.confirm')), <String, int>{}),
    ]) {
      await tester.tap(find.byKey(const ValueKey('settings.clear_usage')));
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(await services.usage.load(), left);
    }
    expect(find.text('Cleared.'), findsOneWidget);
  });

  testWidgets('nach Rückfrage ist alles weg, auch der Stand offener Seiten', (
    tester,
  ) async {
    final services = inMemoryServices();
    await services.profile.setProfile(Profile.expert);
    await pumpApp(tester, services: services);
    await visit(tester, '/tools/all');
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'GEHEIM');
    await run(tester);
    await tester.tap(find.byTooltip('Copy to new tab'));
    await tester.pumpAndSettle();
    await services.favorites.toggle('base64');
    await services.clipboard.add('GEHEIM');
    await visit(tester, '/settings');

    final card = find.byKey(const ValueKey('settings.erase'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(services.favorites.ids, ['base64']);

    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dialog.confirm')));
    await settleDataChange(tester);
    expect(find.text('All data has been deleted.'), findsOneWidget);
    // Wie beim ersten Start.
    expect(find.byKey(const ValueKey('welcome.start')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    final left = await services.storage.keys();
    for (final key in left) {
      expect(
        await services.storage.readString(key).catchError((_) => ''),
        isNot(contains('GEHEIM')),
      );
    }
    // Der Rahmen legt seine leeren Listen gleich wieder an.
    expect(
      left.difference({
        'v1/meta/legacy_import',
        'v1/tabs/index',
        'v1/tabs/active',
      }),
      isEmpty,
    );
  });

  test('Daten der alten App: Schlüssel und Kopie verschwinden', () async {
    SharedPreferences.setMockInitialValues({'favorites': 'x', 'fremd': 'y'});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final store = PrefsKeyValueStore();
    expect(await store.readString('favorites'), 'x');
    await removeLegacyPrefs(['favorites', 'tool_count']);
    expect((await SharedPreferences.getInstance()).getKeys(), {'fremd'});
    expect(await PrefsKeyValueStore().readString('favorites'), isNull);
  });
}
