// Eigene Views (`CustomBody`, ADR-0047, BODY-004): Eingabe-View (divide),
// Ausgabe-View (slow_counter), Vorschau, Zuordnung, Snapshot-Roundtrip und
// Lazy Loading (ADR-0051, NAV-034).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_app/src/location_port.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_app/src/tool_page.dart';
import 'package:gcw_app/src/views/custom_views.dart';
import 'package:gcw_app/tools/generated/custom_views.g.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

final class _FakeLocation implements LocationPort {
  late StreamController<LocationReading> current;

  @override
  Stream<LocationReading> readings() =>
      (current = StreamController<LocationReading>()).stream;
}

void main() {
  setUp(resetViewCache);

  test('Zuordnung: jedes CustomBody hat eine View und umgekehrt', () {
    final custom = {
      for (final d in toolDefinitions)
        if (d.body is CustomBody) d.id,
    };
    expect(
      customViewIds,
      custom,
    ); // generiert aus gcw_app/lib/tools/**/view.dart
    expect(custom, containsAll(['divide', 'slow_counter']));
    // Bild-Tabellen mit eigenem Maler haben dazu einen Schalter (TL-53).
    final special = {
      for (final d in toolDefinitions)
        if (d.body case SymbolTableBody(:final fields)
            when fields.any((f) => f.id == specialEncryptionKey))
          d.id,
    };
    expect(special, hasLength(5));
    expect(symbolPainterIds, {'flag_lookup', ...special});
    // Je eine eigene Eingabe- und Ausgabe-View (R6-4).
    final kinds = {
      for (final d in toolDefinitions)
        if (d.body case CustomBody(:final kind)) kind,
    };
    expect(kinds, containsAll([CustomKind.input, CustomKind.output]));
  });

  testWidgets('Einmessen: Messungen landen im Feld, Fehler im Klartext', (
    tester,
  ) async {
    final location = _FakeLocation();
    await pumpTool(
      tester,
      'coords_averaging',
      services: inMemoryServices(location: location),
    );
    final button = find.byKey(const ValueKey('coords_averaging.measure'));
    await tester.tap(button);
    await tester.pump();
    expect(find.text('Waiting for the location …'), findsOneWidget);
    location.current.add((point: const Coordinate(52.5, 13.25), accuracy: 5));
    location.current.add((point: const Coordinate(52.6, 13.25), accuracy: 5));
    await tester.pump();
    expect(
      find.text('52.5000000, 13.2500000; 5.0\n52.6000000, 13.2500000; 5.0'),
      findsOneWidget,
    );
    expect(find.text('Stop measuring'), findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(location.current.hasListener, isFalse);
    expect(find.text('Start measuring'), findsOneWidget);

    await tester.tap(button);
    await tester.pump();
    location.current.addError(const LocationException(LocationProblem.denied));
    await tester.pump();
    expect(find.text('Start measuring'), findsOneWidget);
    expect(
      find.text('The app is not allowed to read the location.'),
      findsOneWidget,
    );
    await run(tester);
  });

  testWidgets('Farbwähler: Regler schreiben HSV und behalten den Farbton', (
    tester,
  ) async {
    await pumpTool(tester, 'colors');
    Slider slider(String part) =>
        tester.widget(find.byKey(ValueKey('colors.$part')));
    Color? preview() =>
        (tester
                    .widget<Container>(
                      find.byKey(const ValueKey('colors.preview')),
                    )
                    .decoration!
                as BoxDecoration)
            .color;

    // Voreinstellung 255, 155, 0; dann eine Eingabe von Hand.
    expect(preview(), const Color(0xFFFF9B00));
    await enter(tester, 'value', '0, 0, 255');
    await tester.pump();
    expect(preview(), const Color(0xFF0000FF));
    expect(slider('hue').value, 240);

    // Schwarz und zurück: Farbton und Sättigung bleiben.
    slider('value').onChanged!(0);
    await tester.pump();
    expect(preview(), const Color(0xFF000000));
    slider('value').onChanged!(100);
    await tester.pump();
    expect(preview(), const Color(0xFF0000FF));
    await run(tester);
    expect(find.text('#0000FF'), findsWidgets);
  });

  testWidgets('Eingabe-View: a ÷ b nebeneinander, Standardfelder, Ergebnis', (
    tester,
  ) async {
    await pumpTool(tester, 'divide');
    expect(find.byKey(const ValueKey('view.divide')), findsOneWidget);
    await enter(tester, 'numerator', '6');
    await enter(tester, 'denominator', '3');
    await run(tester);
    expect(find.byKey(const ValueKey('result')), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    final a = tester.getTopLeft(find.byKey(const ValueKey('field:numerator')));
    final b = tester.getTopLeft(
      find.byKey(const ValueKey('field:denominator')),
    );
    expect(a.dy, b.dy); // eine Zeile (Breite 500, Textskala 1)
    expect(a.dx, lessThan(b.dx));
  });

  testWidgets('Eingabe-View: bei 360 dp und Textskala 3.0 untereinander', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'divide',
      size: const Size(360, 1400),
      textScale: 3.0,
    );
    expect(tester.takeException(), isNull);
    final a = tester.getTopLeft(find.byKey(const ValueKey('field:numerator')));
    final b = tester.getTopLeft(
      find.byKey(const ValueKey('field:denominator')),
    );
    expect(b.dy, greaterThan(a.dy));
  });

  testWidgets('Fehler bleibt Standard: Division durch 0 markiert das Feld', (
    tester,
  ) async {
    await pumpTool(tester, 'divide');
    await enter(tester, 'numerator', '1');
    await enter(tester, 'denominator', '0');
    await run(tester);
    expect(find.text('Division by zero is not allowed.'), findsWidgets);
  });

  testWidgets('Snapshot-Roundtrip: Werte → Tab → Neustart → Werte', (
    tester,
  ) async {
    final services = inMemoryServices();
    final seed = TabsController(services)
      ..duplicate(await services.loadTool('divide'), {
        'numerator': 6,
        'denominator': 3,
      });
    final reloaded = TabsController(services);
    await reloaded.load();
    expect(reloaded.tabs.single.id, seed.tabs.single.id);
    await pumpTool(
      tester,
      'divide',
      values: reloaded.tabs.single.values,
      services: services,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field:numerator')),
        matching: find.text('6'),
      ),
      findsOneWidget,
    );
  });

  test(
    'Views laden lazy: erst nach ensureCustomView, einmal, deferred',
    () async {
      final divide = toolDefinitions.firstWhere((d) => d.id == 'divide');
      final rot13 = toolDefinitions.firstWhere((d) => d.id == 'rotation_rot13');
      var loads = 0;
      viewModuleLoader = (id) {
        loads++;
        return loadCustomViewModule(id);
      };
      expect(customViewFor(divide), isNull); // noch nicht geladen
      expect(await ensureCustomView(rot13), isNull); // keine View: kein Laden
      expect(loads, 0);
      final view = await ensureCustomView(divide);
      expect(view, isNotNull);
      expect(customViewFor(divide), same(view));
      await ensureCustomView(divide);
      expect(loads, 1);
    },
  );

  testWidgets('Platzhalter, solange die View lädt; danach die View', (
    tester,
  ) async {
    // `loadLibrary()` läuft im echten Ereignis-Loop; das Modul daher vorab holen
    // und den Lader nur am Tor warten lassen.
    final module = (await tester.runAsync(
      () => loadCustomViewModule('divide'),
    ))!;
    final gate = Completer<void>();
    viewModuleLoader = (id) async {
      await gate.future;
      return module;
    };
    final services = inMemoryServices();
    final entry = await services.loadTool('divide');
    setSurface(tester, const Size(500, 1400));
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          locale: 'en',
          themeMode: ThemeMode.light,
          fontLevel: FontSizeLevel.medium,
          onLocaleChanged: (_) {},
          onThemeToggled: () {},
          onFontLevelChanged: (_) {},
          child: Scaffold(
            body: ToolPage(entry: entry, services: services),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('view.loading')), findsOneWidget);
    expect(find.byKey(const ValueKey('view.divide')), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('view.loading')), findsNothing);
    expect(find.byKey(const ValueKey('view.divide')), findsOneWidget);
  });

  testWidgets('Ladefehler: Standardformular bleibt, Fehler wird gemeldet', (
    tester,
  ) async {
    viewModuleLoader = (id) => Future.error(StateError('Teilprogramm fehlt'));
    final reported = <Object>[];
    final old = FlutterError.onError;
    FlutterError.onError = (d) => reported.add(d.exception);
    addTearDown(() => FlutterError.onError = old);
    await pumpTool(tester, 'divide');
    expect(find.byKey(const ValueKey('view.divide')), findsNothing);
    expect(find.byKey(const ValueKey('field:numerator')), findsOneWidget);
    expect(reported.single, isA<StateError>());
  });

  test('Vorschau der eigenen View hat Vorrang (NAV-031 a)', () async {
    final services = inMemoryServices();
    await ensureCustomView(toolDefinitions.firstWhere((d) => d.id == 'divide'));
    final controller = TabsController(services);
    controller.duplicate(await services.loadTool('divide'), {
      'numerator': 6,
      'denominator': 3,
    });
    final preview = controller.previewOf(
      controller.tabs.single,
      title: 'Division',
    );
    expect(preview.subtitle, '6 ÷ 3');
    // Ohne Werte: Rückfall auf die Standardvorschau, kein Fehler.
    final empty = TabsController(services)
      ..duplicate(await services.loadTool('divide'), const {});
    expect(
      empty.previewOf(empty.tabs.single, title: 'Division').title,
      'Division',
    );
  });

  testWidgets(
    'Ausgabe-View: großer Zähler, display angezeigt, copy kopierbar',
    (tester) async {
      final services = inMemoryServices();
      mockSystemClipboard(tester);
      await pumpTool(
        tester,
        'slow_counter',
        values: {'limit': 7},
        services: services,
      );
      await run(tester); // Betriebsart manual: Knopf „Run“
      expect(find.byKey(const ValueKey('view.counter')), findsOneWidget);
      expect(find.text('Counted up to'), findsOneWidget);
      expect(
        tester
            .widget<SelectableText>(find.byKey(const ValueKey('result')))
            .data,
        '7',
      );
      await tester.tap(find.byKey(const ValueKey('gcw_copy')));
      await tester.pumpAndSettle();
      expect((await services.clipboard.load()).first.text, '7');
    },
  );
}
