/// Widget-Tests für den Rahmen: Ziele, Tabs, Verlauf, Favoriten, Einstellungen.
///
/// Tool-spezifische UI-Tests stehen in `field_renderer_test.dart` (pumpTool);
/// hier geht es um das Zusammenspiel in der ganzen App (`pumpApp`).
///
/// Flutter-Testbegriffe für Einsteiger:
/// - `testWidgets` baut die App in einer Test-Umgebung ohne Gerät.
/// - `pump` zeichnet einen Frame, `pumpAndSettle` wartet, bis keine Animation
///   und kein Timer mehr läuft.
/// - `find.byKey` sucht über den `Key`, nicht über sichtbaren Text – stabiler
///   gegen Übersetzungen.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/tool_tile.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

/// Merkt sich gesendete Fehlerberichte (statt sie zu verschicken).
final class _RecordingSink implements ReportSink {
  final List<ErrorReport> sent = [];
  @override
  Future<void> send(ErrorReport report) async => sent.add(report);
}

void main() {
  test('loadTool meldet unbekannte ID', () async {
    await expectLater(
      inMemoryServices().loadTool('gibt_es_nicht'),
      throwsA(isA<UnknownToolException>()),
    );
  });

  testWidgets('compact: vier Ziele, Tabs-Zähler, im Tool ausgeblendet', (
    tester,
  ) async {
    await pumpApp(tester);
    final bar = find.byType(NavigationBar);
    for (final label in ['Start', 'Tools', 'Favorites', 'Tabs']) {
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('nav.tabs.counter')), findsOneWidget);

    await openFromList(tester, 'ROT-13');
    expect(find.byType(NavigationBar), findsNothing); // APP-8
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Gruppe: feste Reihenfolge statt A–Z (T3)', (tester) async {
    await pumpApp(tester);
    await visit(tester, '/group/letter_codes');
    double top(String id) =>
        tester.getTopLeft(find.byKey(ValueKey('tool.$id'))).dy;
    // Nach Titel stünde „Base64“ vor „ROT-13“.
    expect(top('rotation_rot13'), lessThan(top('base64')));
    expect(top('base64'), lessThan(top('multi_tool')));
  });

  testWidgets('Öffnen ohne Tab, Kopie erzeugt einen Tab (U3)', (tester) async {
    await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await tester.tap(find.byTooltip('Copy to new tab'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // Vorschau verworfen, ein echter Tab bleibt (STATE-013).
    final counter = find.byKey(const ValueKey('nav.tabs.counter'));
    expect(
      find.descendant(of: counter, matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('Tabs-Sheet: wechseln und schließen', (tester) async {
    await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await tester.tap(find.byTooltip('Copy to new tab'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tabs').last);
    await tester.pumpAndSettle();
    final sheet = find.byKey(const ValueKey('tabs.sheet'));
    expect(
      find.descendant(of: sheet, matching: find.text('ROT-13')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: sheet, matching: find.byTooltip('Close')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No tools open.'), findsOneWidget);
  });

  testWidgets('Tab überlebt einen Neustart', (tester) async {
    final services = await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await tester.tap(find.byTooltip('Copy to new tab'));
    await tester.pumpAndSettle();
    await tester.pump(
      const Duration(milliseconds: 500),
    ); // entprellter Snapshot

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(GcWizardApp(services: services));
    await tester.pumpAndSettle();
    // ui:ST-113: Nach dem Neustart steht die Startseite, der Tab ist da.
    expect(find.byType(NavigationBar), findsOneWidget);
    final counter = find.byKey(const ValueKey('nav.tabs.counter'));
    expect(
      find.descendant(of: counter, matching: find.text('1')),
      findsOneWidget,
    );
    await tester.tap(find.text('Tabs').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('tabs.sheet')),
        matching: find.text('ROT-13'),
      ),
    );
    await tester.pumpAndSettle();
    // Eingabefeld; das Ergebnis (Rotation 0) enthält den Text ebenfalls.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field:input')),
        matching: find.text('Hello'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Tab kopieren: Kopie hinter dem Original, Seite bleibt', (
    tester,
  ) async {
    final services = await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'A');
    await tester.tap(find.byTooltip('Copy to new tab')); // Vorschau → Tab 1
    await tester.pumpAndSettle();
    await enter(tester, 'input', 'B');
    await tester.tap(
      find.byTooltip('Copy to new tab'),
    ); // Tab 1 → Kopie dahinter
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    final ids = await services.storage.readStringList('v1/tabs/index');
    expect(ids, hasLength(2));
    // Angezeigt bleibt das Original (APP-139).
    final active = await services.storage.readString('v1/tabs/active');
    expect(active, ids!.first);
  });

  testWidgets('Favorit setzen erscheint unter Favoriten', (tester) async {
    await pumpApp(tester);
    await visit(tester, '/tools/all');
    await openFromList(tester, 'Quadratic equation');
    await tester.tap(find.byKey(const ValueKey('favorite')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('tool.quadratic_equation')),
      findsOneWidget,
    );
  });

  testWidgets('Standard-Koordinatenformat gilt beim Öffnen (D2.1)', (
    tester,
  ) async {
    final services = inMemoryServices();
    await services.storage.writeString(
      'v1/settings/coord.default',
      'coords_dmm',
    );
    await pumpApp(tester, services: services);
    await visit(tester, '/tools/all');
    await openFromList(tester, 'Coordinate format');
    expect(find.byKey(const ValueKey('field:input.latDeg')), findsOneWidget);
  });

  testWidgets('Verlauf speichert und öffnet den Stand erneut', (tester) async {
    await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await run(tester);
    // Erst beim Schließen wird gespeichert (STATE-015).
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    expect(find.text('rotation_rot13'), findsNothing); // Titel statt ID
    final item = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('ROT-13'),
    );
    await tester.tap(item);
    await tester.pumpAndSettle();
    // Eingabefeld; das Ergebnis (Rotation 0) enthält den Text ebenfalls.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field:input')),
        matching: find.text('Hello'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Alle Tools: A–Z mit Buchstabentrennern, „Zuletzt“ ohne', (
    tester,
  ) async {
    await pumpApp(tester);
    await visit(tester, '/tools/all');
    expect(find.byKey(const ValueKey('gcw_grouped_list')), findsOneWidget);
    expect(find.byKey(const ValueKey('gcw_grouped_list.letter.R')), findsOne);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await run(tester);
    await tester.tap(find.byIcon(Icons.close)); // speichert Nutzung
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recent'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gcw_grouped_list')), findsNothing);
    final first = find.byType(ListTile).first;
    expect(
      find.descendant(of: first, matching: find.text('ROT-13')),
      findsOneWidget,
    );
  });

  testWidgets('„Häufig“: meistgenutzte zuerst, Familien als Summe', (
    tester,
  ) async {
    final services = inMemoryServices();
    await services.usage.raise({
      'rotation_rot13': 3,
      'rotation/rot5': 2,
      'rotation/rot18': 2,
      'base64': 1,
    });
    await pumpApp(tester, services: services);
    await visit(tester, '/tools/all');
    await tester.tap(find.text('Often'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gcw_grouped_list')), findsNothing);
    expect(
      [
        for (final tile in tester.widgetList<ToolTile>(find.byType(ToolTile)))
          tile.tool.id,
      ].take(3),
      ['rotation', 'rotation_rot13', 'base64'],
    );
  });

  testWidgets('Sprache, Theme und Schriftgröße wirken sofort', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('nav.menu.bar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await chooseLanguage(tester, 'Deutsch');
    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.text('Hell'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    await tester.tap(find.text('Groß'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Einstellungen'));
    expect(MediaQuery.textScalerOf(context).scale(10), greaterThan(11));
  });

  testWidgets(
    'Einstellungen „Aufräumen“: Wert wird gespeichert und angewendet',
    (tester) async {
      final services = inMemoryServices(now: () => DateTime(2026, 3, 31));
      HistoryEntry entry(String id, int daysAgo) => HistoryEntry(
        id: id,
        toolId: 'rotation_rot13',
        at: DateTime(2026, 3, 31).subtract(Duration(days: daysAgo)),
        summary: id,
        values: const {},
      );
      await services.history.add(entry('alt', 20));
      await services.history.add(entry('neu', 2));
      await pumpApp(tester, services: services);
      // Standard 30 Tage: beim Start bleibt alles.
      expect((await services.history.load()), hasLength(2));

      await tester.tap(find.byKey(const ValueKey('nav.menu.bar')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Clean-up'), findsOneWidget);
      expect(find.text('0 = never clean up'), findsOneWidget);

      final field = find.byKey(const ValueKey('settings.history_days'));
      await tester.ensureVisible(field);
      await tester.enterText(field, '10');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        await services.storage.readString('v1/settings/history.keep_days'),
        '10',
      );
      expect((await services.history.load()).map((e) => e.id), ['neu']);
    },
  );
  testWidgets('expanded: Seitenleiste bleibt im Tool sichtbar (APP-18)', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1200, 900));
    expect(find.byKey(const ValueKey('nav.menu')), findsOneWidget);
    expect(find.text('Open tools'), findsOneWidget);
    await visit(tester, '/search');
    await tester.enterText(find.byKey(const ValueKey('search')), 'rot13');
    await tester.pump();
    await openFromList(tester, 'ROT-13');
    expect(find.byKey(const ValueKey('nav.start')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Widget-Fehler: ruhiger Hinweis und genau ein Dialog (Q1)', (
    tester,
  ) async {
    // Die globalen Hooks setzt `installErrorHandlers` in `main`. Der Test ruft
    // dieselben Bausteine direkt auf, statt die Hooks des Test-Rahmens zu ersetzen.
    await pumpApp(tester);
    final sink = _RecordingSink();
    resetErrorNoticeForTest();
    showErrorDialog(reports: sink);
    showErrorDialog(
      reports: sink,
    ); // zweiter Fehler innerhalb 10 s → kein zweiter Hinweis
    await tester.pumpAndSettle();
    // ui:ERR-38: zuerst nur eine Snackbar, der Dialog erst über „Details“.
    expect(find.byKey(const ValueKey('error.notice')), findsOneWidget);
    expect(find.byKey(const ValueKey('error.dialog')), findsNothing);
    await tester.tap(find.byType(SnackBarAction));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('error.dialog')), findsOneWidget);
    expect(find.text('Send report'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('error.dialog')), findsNothing);
    expect(sink.sent, isEmpty); // Opt-in: ohne Tippen wird nichts gesendet

    // „Bericht senden“ übergibt genau einen Bericht mit dem Code (ERR-010).
    resetErrorNoticeForTest();
    showErrorDialog(reports: sink);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SnackBarAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(sink.sent.map((r) => r.code), ['error_internal']);

    // Ersatz-Widget statt Grey-Screen, übersetzt.
    await tester.pumpWidget(
      MaterialApp(home: errorPlaceholder(FlutterErrorDetails(exception: 'x'))),
    );
    expect(
      find.text('This part of the screen could not be drawn.'),
      findsOneWidget,
    );
  });
}
