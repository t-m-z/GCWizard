// Willkommensseite, Profil und die beiden Startseiten (UIX-APP-005 bis 007,
// UIX-SCR-001, ui:APP-23–52).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/profile.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Tools mit bekannter Reihenfolge bei „Zuletzt“ und „Häufig“.
Future<AppServices> _used(Map<String, int> times) async {
  final storage = InMemoryKeyValueStore();
  for (final (i, MapEntry(:key, :value)) in times.entries.indexed) {
    await storage.writeString(
      'v1/usage/$key',
      '{"v":1,"data":{"count":$value,'
          '"lastUsed":"${DateTime(2026, 1, 1 + i).toIso8601String()}"}}',
    );
  }
  return inMemoryServices(storage: storage);
}

void main() {
  group('Willkommensseite', () {
    testWidgets('Erststart: „Neu hier“ gewählt, „Los geht\'s“ führt zur '
        'Startseite', (tester) async {
      final semantics = tester.ensureSemantics();
      final storage = InMemoryKeyValueStore();
      final services = inMemoryServices(storage: storage, welcome: true);
      await pumpApp(tester, services: services);
      expect(locationOf(tester), '/welcome');
      expect(find.byType(NavigationBar), findsNothing); // außerhalb des Rahmens
      expect(
        tester.getSemantics(_key('welcome.newcomer')),
        isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
      );
      expect(
        tester.getSemantics(_key('welcome.expert')),
        isSemantics(isChecked: false, isInMutuallyExclusiveGroup: true),
      );

      await _tap(tester, _key('welcome.start'));
      expect(locationOf(tester), '/');
      expect(find.text('Popular tools'), findsOneWidget);
      // Ohne „Nie wieder anzeigen“ kommt die Seite beim nächsten Start wieder.
      final next = ProfileStore(storage);
      await next.ready;
      expect(next.needsWelcome, isTrue);
      semantics.dispose();
    });

    testWidgets('„Erfahren“ und „Nie wieder anzeigen“ bleiben gespeichert', (
      tester,
    ) async {
      final storage = InMemoryKeyValueStore();
      final services = inMemoryServices(storage: storage, welcome: true);
      await pumpApp(tester, services: services);
      await _tap(tester, _key('welcome.expert'));
      await _tap(tester, _key('welcome.never_again'));
      await _tap(tester, _key('welcome.start'));
      expect(find.text('Recently used'), findsOneWidget);

      final next = ProfileStore(storage);
      await next.ready;
      expect(next.needsWelcome, isFalse);
      expect(next.profile, Profile.expert);
    });

    testWidgets('Zurück schließt sie nicht; die Sprache wirkt sofort', (
      tester,
    ) async {
      await pumpApp(tester, services: inMemoryServices(welcome: true));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/welcome');
      await _tap(tester, find.text('Deutsch'));
      expect(find.text('Willkommen bei GC Wizard'), findsOneWidget);
    });

    testWidgets('Link auf ein Tool umgeht sie, sie steht weiter aus', (
      tester,
    ) async {
      final services = inMemoryServices(welcome: true);
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/tool/rotation_rot13';
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await pumpApp(tester, services: services);
      expect(locationOf(tester), '/tool/rotation_rot13');
      expect(services.profile.needsWelcome, isTrue);
    });

    test('kaputte Datensätze: „Neu hier“, Seite erscheint', () async {
      final storage = InMemoryKeyValueStore();
      await storage.writeString('v1/settings/profile', 'profi');
      await storage.writeString('v1/meta/app', '{');
      final store = ProfileStore(storage);
      await store.ready;
      expect(store.profile, Profile.newcomer);
      expect(store.needsWelcome, isTrue);
    });
  });

  group('Startseite', () {
    testWidgets('„Neu hier“: Tipp und Einstiege, unbekannte IDs fehlen', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(find.text('New here?'), findsOneWidget);
      expect(_key('card.rotation_rot13'), findsOneWidget);
      expect(_key('card.alphabet_values'), findsOneWidget); // über den Alias
      await _tap(tester, find.text('All ›'));
      expect(locationOf(tester), '/tools/all');
      await _tap(tester, find.byType(BackButton));
      expect(locationOf(tester), '/tools');
    });

    testWidgets('Suche ersetzt den Inhalt, das X bringt ihn zurück', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.enterText(_key('search'), 'rot13');
      await tester.pumpAndSettle();
      expect(find.text('New here?'), findsNothing);
      expect(_key('tool.rotation_rot13'), findsOneWidget);
      await _tap(tester, find.byTooltip('Clear'));
      expect(find.text('New here?'), findsOneWidget);
    });

    testWidgets('„Erfahren“ ohne Nutzung: Leerkarten', (tester) async {
      final services = inMemoryServices();
      await services.profile.setProfile(Profile.expert);
      await pumpApp(tester, services: services);
      expect(find.text('Nothing used yet.'), findsNWidgets(2));
      expect(find.textContaining('Tap the star'), findsOneWidget);
      expect(find.text('New here?'), findsNothing);
    });

    testWidgets('„Erfahren“: zuletzt 3, häufig 4, Favoriten nach Titel', (
      tester,
    ) async {
      final services = await _used({
        'divide': 9,
        'base64': 2,
        'beghilos': 5,
        'hex_dump': 1,
        'rotation_rot13': 7,
        'entfernt': 99, // Tool gibt es nicht mehr
      });
      await services.profile.setProfile(Profile.expert);
      await services.favorites.toggle('rotation_rot13');
      await services.favorites.toggle('base64');
      await services.history.add(
        HistoryEntry(
          id: 'h1',
          toolId: 'rotation_rot13',
          at: DateTime(2026),
          summary: 'Hello',
          values: const {'input': 'Hello'},
        ),
      );
      await pumpApp(tester, services: services);

      List<String> ids(String prefix) => [
        for (final e
            in find
                .byWidgetPredicate(
                  (w) => switch (w.key) {
                    ValueKey<String>(:final value) => value.startsWith(prefix),
                    _ => false,
                  },
                )
                .evaluate())
          (e.widget.key! as ValueKey<String>).value.substring(prefix.length),
      ];
      expect(ids('tool.'), ['rotation_rot13', 'hex_dump', 'beghilos']);
      expect(ids('card.'), [
        ...['base64', 'rotation_rot13'],
        ...['divide', 'rotation_rot13', 'beghilos', 'base64'],
      ]);
      expect(find.text('9×'), findsOneWidget);
      expect(_key('resume.rotation_rot13'), findsOneWidget);

      // „Alle ›“ bei „Zuletzt benutzt“ öffnet die Liste so sortiert.
      await _tap(tester, find.text('All ›'));
      expect(locationOf(tester), '/tools/all');
      expect(ids('tool.').first, 'rotation_rot13');
    });

    testWidgets('Langdruck auf eine Karte öffnet das Zeilenmenü', (
      tester,
    ) async {
      final services = await pumpApp(tester);
      await tester.longPress(_key('card.rotation_rot13'));
      await tester.pumpAndSettle();
      await _tap(tester, _key('tool.menu.favorite'));
      expect(services.favorites.ids, ['rotation_rot13']);
    });
  });

  testWidgets('Profil wechseln: im Menü hin, in den Einstellungen zurück', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    await _tap(tester, _key('nav.menu.bar'));
    await _tap(tester, _key('menu.expert'));
    expect(services.profile.profile, Profile.expert);
    expect(_key('menu.expert'), findsNothing); // das Sheet bleibt offen
    await _tap(tester, find.text('Settings'));
    await _tap(tester, find.text('New here'));
    expect(services.profile.profile, Profile.newcomer);
    await _tap(tester, find.byType(BackButton));
    expect(find.text('New here?'), findsOneWidget);
  });

  testWidgets('360 dp und Textskala 3.0: kein Überlauf (UIX-SCR-012)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = await _used({'divide': 9, 'base64': 2, 'beghilos': 5});
    await services.favorites.toggle('coordinate_format');
    await pumpApp(tester, services: services, size: const Size(360, 640));
    expect(tester.takeException(), isNull);
    await services.profile.setProfile(Profile.expert);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await visit(tester, '/welcome');
    expect(_key('welcome.start'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
