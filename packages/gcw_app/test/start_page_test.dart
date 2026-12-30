// Willkommensseite, Profil und die beiden Startseiten (UIX-APP-005 bis 007,
// UIX-SCR-001, ui:APP-23–52).
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/home_layout.dart';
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
  await tester.pumpAndSettle();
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

    testWidgets('gespeichertes Profil ist vorgewählt', (tester) async {
      final storage = InMemoryKeyValueStore();
      await storage.writeString('v1/settings/profile', 'expert');
      final services = inMemoryServices(storage: storage, welcome: true);
      await pumpApp(tester, services: services);
      expect(locationOf(tester), '/welcome');
      await _tap(tester, _key('welcome.start'));
      expect(services.profile.profile, Profile.expert);
      expect(find.text('Recently used'), findsOneWidget);
    });

    testWidgets('Zurück schließt sie nicht; die Sprache wirkt sofort', (
      tester,
    ) async {
      await pumpApp(tester, services: inMemoryServices(welcome: true));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/welcome');
      await chooseLanguage(tester, 'Deutsch');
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
      expect(_key('category.cryptography'), findsOneWidget);
      expect(_key('category.games'), findsOneWidget);
      await _tap(tester, find.text('All ›').first);
      expect(locationOf(tester), '/tools/all');
      await _tap(tester, find.byType(BackButton));
      expect(locationOf(tester), '/tools');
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
        'quadratic_equation': 9,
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
        ...['quadratic_equation', 'rotation_rot13', 'beghilos', 'base64'],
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
    final services = await _used({
      'quadratic_equation': 9,
      'base64': 2,
      'beghilos': 5,
    });
    await services.favorites.toggle('coordinate_format');
    await pumpApp(tester, services: services, size: const Size(360, 640));
    expect(tester.takeException(), isNull);
    await services.profile.setProfile(Profile.expert);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final mode in [BlockMode.list, BlockMode.tiles]) {
      await services.profile.setHome(
        HomeLayout([
          for (final id in HomeBlockId.values) (id: id, mode: mode),
        ], 5),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: mode.name);
    }
    await _tap(tester, _key('start.customize'));
    expect(_key('customize.sheet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final page in [
      '/tools',
      '/category/cryptography',
      '/category/symbol_tables',
    ]) {
      await visit(tester, page);
      expect(tester.takeException(), isNull, reason: page);
    }
    await visit(tester, '/welcome');
    expect(_key('welcome.start'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('Kategorien', () {
    testWidgets('Tools-Wurzel → Kategorie → Gruppe → Tool und zurück', (
      tester,
    ) async {
      await pumpApp(tester);
      await visit(tester, '/tools');
      expect(find.text('${toolDefinitions.length} tools'), findsOneWidget);
      await _tap(tester, _key('category.cryptography'));
      expect(locationOf(tester), '/category/cryptography');
      expect(_key('search'), findsOneWidget); // ab 13 Einträgen (ui:APP-92)
      expect(_key('tool.rotation_rot13'), findsNothing); // steckt in der Gruppe
      await tester.dragUntilVisible(
        _key('group.group.letter_codes'),
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await _tap(tester, _key('group.group.letter_codes'));
      expect(locationOf(tester), '/group/letter_codes');
      expect(_key('search'), findsNothing); // unter 13 Einträgen
      await _tap(tester, _key('tool.rotation_rot13'));
      expect(locationOf(tester), '/tool/rotation_rot13');
      await _tap(tester, find.byType(BackButton));
      expect(locationOf(tester), '/group/letter_codes');
    });

    testWidgets('große Kategorie: Suche in der Liste zählt mit', (
      tester,
    ) async {
      await pumpApp(tester);
      await visit(tester, '/category/symbol_tables');
      await tester.enterText(_key('search'), 'adlam');
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^1 of \d+ entries$')),
        findsOneWidget,
      );
      expect(_key('tool.symboltables_adlam'), findsOneWidget);
    });
  });

  group('Startseite anpassen', () {
    Future<AppServices> open(WidgetTester tester) async {
      final services = inMemoryServices();
      await services.profile.setProfile(Profile.expert);
      await pumpApp(tester, services: services);
      await _tap(tester, _key('start.customize'));
      return services;
    }

    List<String> order(AppServices services) => [
      for (final block in services.profile.home.blocks) block.id.name,
    ];

    testWidgets('Modus und Länge wirken sofort und bleiben gespeichert', (
      tester,
    ) async {
      final services = await open(tester);
      await _tap(
        tester,
        find.descendant(
          of: _key('customize.intents'),
          matching: find.text('List'),
        ),
      );
      await _tap(tester, find.text('5 entries'));
      expect(_key('intent.unknown'), findsOneWidget); // hinter dem Sheet
      final next = ProfileStore(services.storage);
      await next.ready;
      expect(next.home.encode(), services.profile.home.encode());
      expect(next.home.length, 5);
      await _tap(tester, _key('customize.done'));
      await _tap(tester, _key('intent.unknown'));
      expect(locationOf(tester), '/tools');
    });

    testWidgets('Reihenfolge: ziehen und Pfeiltasten', (tester) async {
      final services = await open(tester);
      expect(order(services), ['recent', 'favs', 'freq', 'intents', 'cats']);
      Finder handle(String id) => find.descendant(
        of: _key('customize.$id'),
        matching: find.byIcon(Icons.drag_handle),
      );
      final step =
          tester.getCenter(handle('favs')).dy -
          tester.getCenter(handle('recent')).dy;
      final drag = await tester.startGesture(
        tester.getCenter(handle('recent')),
      );
      for (var i = 0; i < 12; i++) {
        await drag.moveBy(Offset(0, step / 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(order(services), ['favs', 'recent', 'freq', 'intents', 'cats']);

      // Der Fokus bleibt beim Verschieben am Griff.
      Focus.of(tester.element(handle('favs'))).requestFocus();
      await tester.pump();
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
      }
      expect(order(services), ['recent', 'freq', 'favs', 'intents', 'cats']);
    });

    testWidgets('Profilwechsel fragt nur bei angepasster Startseite', (
      tester,
    ) async {
      final services = await open(tester);
      await services.profile.setHome(services.profile.home.withLength(5));
      await visit(tester, '/settings');
      await _tap(tester, find.text('New here'));
      await _tap(tester, find.text('Cancel'));
      expect(services.profile.profile, Profile.expert);
      expect(services.profile.home.length, 5);

      await _tap(tester, find.text('New here'));
      await _tap(tester, _key('profile.confirm.ok'));
      expect(services.profile.profile, Profile.newcomer);
      expect(services.profile.home.customized, isFalse);

      await _tap(tester, find.text('Experienced'));
      await _tap(tester, find.text('New here'));
      expect(_key('profile.confirm'), findsNothing);
      expect(services.profile.profile, Profile.newcomer);
    });

    test('gespeicherter Satz: unbekannt, doppelt, fehlend, falsche Länge', () {
      final layout = HomeLayout.parse(
        '{"v":1,"data":{"len":4,"blocks":[{"id":"cats","mode":"list"},'
        '{"id":"neu","mode":"list"},{"id":"cats","mode":"tiles"},'
        '{"id":"favs","mode":"riesig"}]}}',
      );
      expect(layout.length, 3);
      expect(layout.blocks.take(2), [
        (id: HomeBlockId.cats, mode: BlockMode.list),
        (id: HomeBlockId.favs, mode: BlockMode.off),
      ]);
      expect(layout.blocks, hasLength(HomeBlockId.values.length));
      for (final broken in [null, '{', '[]', '{"v":2,"data":{"blocks":[]}}']) {
        expect(HomeLayout.parse(broken).customized, isFalse, reason: broken);
      }
    });
  });
}
