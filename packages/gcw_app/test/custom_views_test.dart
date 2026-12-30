// Eigene Views (`CustomBody`, ADR-0047, BODY-004): Eingabe-View (colors,
// coords_averaging), Vorschau, Zuordnung, Snapshot-Roundtrip und
// Lazy Loading (ADR-0051, NAV-034).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_app/src/location_port.dart';
import 'package:gcw_app/src/tabs_controller.dart';
import 'package:gcw_app/src/tool_page.dart';
import 'package:gcw_app/src/views/custom_views.dart';
import 'package:gcw_app/src/views/tool_view.dart';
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

/// Keine View der App hat bisher eine eigene Vorschau.
final class _PreviewView extends ToolViewBuilder {
  const _PreviewView();

  @override
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) =>
      values.isEmpty
      ? null
      : TabPreview(title, subtitle: 'Vorschau ${values['value']}');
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
    expect(custom, containsAll(['colors', 'wherigo']));
    // Bild-Tabellen mit eigenem Maler haben dazu einen Schalter (TL-53).
    final special = {
      for (final d in toolDefinitions)
        if (d.body case SymbolTableBody(:final fields)
            when fields.any((f) => f.id == specialEncryptionKey))
          d.id,
    };
    expect(special, hasLength(5));
    expect(symbolPainterIds, special);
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

  testWidgets('Eingabe-View: bei 360 dp und Textskala 3.0 kein Überlauf', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'colors',
      size: const Size(360, 1400),
      textScale: 3.0,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('view.colors')), findsOneWidget);
  });

  testWidgets('Snapshot-Roundtrip: Werte → Tab → Neustart → Werte', (
    tester,
  ) async {
    final services = inMemoryServices();
    final seed = TabsController(services)
      ..duplicate(await services.loadTool('colors'), {
        'space': 'hex',
        'value': '#112233',
      });
    final reloaded = TabsController(services);
    await reloaded.load();
    expect(reloaded.tabs.single.id, seed.tabs.single.id);
    await pumpTool(
      tester,
      'colors',
      values: reloaded.tabs.single.values,
      services: services,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field:value')),
        matching: find.text('#112233'),
      ),
      findsOneWidget,
    );
  });

  test(
    'Views laden lazy: erst nach ensureCustomView, einmal, deferred',
    () async {
      final colors = toolDefinitions.firstWhere((d) => d.id == 'colors');
      final rot13 = toolDefinitions.firstWhere((d) => d.id == 'rotation_rot13');
      var loads = 0;
      viewModuleLoader = (id) {
        loads++;
        return loadCustomViewModule(id);
      };
      expect(customViewFor(colors), isNull); // noch nicht geladen
      expect(await ensureCustomView(rot13), isNull); // keine View: kein Laden
      expect(loads, 0);
      final view = await ensureCustomView(colors);
      expect(view, isNotNull);
      expect(customViewFor(colors), same(view));
      await ensureCustomView(colors);
      expect(loads, 1);
    },
  );

  testWidgets('Platzhalter, solange die View lädt; danach die View', (
    tester,
  ) async {
    // `loadLibrary()` läuft im echten Ereignis-Loop; das Modul daher vorab holen
    // und den Lader nur am Tor warten lassen.
    final module = (await tester.runAsync(
      () => loadCustomViewModule('colors'),
    ))!;
    final gate = Completer<void>();
    viewModuleLoader = (id) async {
      await gate.future;
      return module;
    };
    final services = inMemoryServices();
    final entry = await services.loadTool('colors');
    setSurface(tester, const Size(500, 1400));
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          locale: 'en',
          themeMode: ThemeMode.light,
          fontLevel: FontSizeLevel.medium,
          onLocaleChanged: (_) {},
          onThemeChanged: (_) {},
          onFontLevelChanged: (_) {},
          child: Scaffold(
            body: ToolPage(entry: entry, services: services),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('view.loading')), findsOneWidget);
    expect(find.byKey(const ValueKey('view.colors')), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('view.loading')), findsNothing);
    expect(find.byKey(const ValueKey('view.colors')), findsOneWidget);
  });

  testWidgets('Ladefehler: Standardformular bleibt, Fehler wird gemeldet', (
    tester,
  ) async {
    viewModuleLoader = (id) => Future.error(StateError('Teilprogramm fehlt'));
    final reported = <Object>[];
    final old = FlutterError.onError;
    FlutterError.onError = (d) => reported.add(d.exception);
    addTearDown(() => FlutterError.onError = old);
    await pumpTool(tester, 'colors');
    expect(find.byKey(const ValueKey('view.colors')), findsNothing);
    expect(find.byKey(const ValueKey('field:value')), findsOneWidget);
    expect(reported.single, isA<StateError>());
  });

  test('Vorschau der eigenen View hat Vorrang (NAV-031 a)', () async {
    viewModuleLoader = (_) async => const _PreviewView();
    final services = inMemoryServices();
    await ensureCustomView(toolDefinitions.firstWhere((d) => d.id == 'colors'));
    final controller = TabsController(services);
    controller.duplicate(await services.loadTool('colors'), {
      'space': 'hex',
      'value': '#112233',
    });
    final preview = controller.previewOf(
      controller.tabs.single,
      title: 'Color converter',
    );
    expect(preview.subtitle, 'Vorschau #112233');
    // Ohne Werte: Rückfall auf die Standardvorschau, kein Fehler.
    final empty = TabsController(services)
      ..duplicate(await services.loadTool('colors'), const {});
    expect(
      empty.previewOf(empty.tabs.single, title: 'Color converter').title,
      'Color converter',
    );
  });
}
