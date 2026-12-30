// „Fortsetzen“-Pille und Zeilenmenü (R6-1, UI-Spec `GcwListItem`).
//
// Breit (>= 600 dp): sichtbares ⋮ neben der Zeile. Kompakt: Langdruck öffnet
// das Menü als Sheet, sonst bleibt alles wie bisher.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/tool_tile.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

const _rot = 'rotation_rot13';
final _now = DateTime(2026, 1, 1);

Future<void> _search(WidgetTester tester, String text) async {
  await visit(tester, '/search');
  await tester.enterText(find.byKey(const ValueKey('search')), text);
  await tester.pumpAndSettle();
}

void main() {
  test('resumeLabel: Grenzen der Zeitangabe', () {
    String label(Duration age) => resumeLabel('en', _now.subtract(age), _now);
    expect(label(const Duration(seconds: 30)), 'Resume · just now');
    expect(label(const Duration(minutes: 3)), 'Resume · 3 min ago');
    expect(label(const Duration(minutes: 59)), 'Resume · 59 min ago');
    expect(label(const Duration(hours: 2)), 'Resume · 2 h ago');
    expect(label(const Duration(days: 3)), 'Resume · 3 d ago');
  });

  group('Pille „Fortsetzen“', () {
    testWidgets('ohne Stand keine Pille', (tester) async {
      await pumpApp(tester);
      expect(find.byKey(const ValueKey('resume.$_rot')), findsNothing);
    });

    testWidgets('Verlaufsstand: Pille mit Zeit, Tippen öffnet mit Werten', (
      tester,
    ) async {
      final services = inMemoryServices();
      await services.history.add(
        HistoryEntry(
          id: 'h1',
          toolId: _rot,
          at: _now.subtract(const Duration(minutes: 3)),
          summary: 'x',
          values: const {'input': 'Hello'},
        ),
      );
      await pumpApp(tester, services: services);
      await _search(tester, 'rot13');
      final pill = find.byKey(const ValueKey('resume.$_rot'));
      expect(pill, findsOneWidget);
      expect(find.text('Resume · 3 min ago'), findsOneWidget);
      await tester.tap(pill);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('field:input')),
          matching: find.text('Hello'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('offener Tab hat Vorrang und wird wieder angezeigt', (
      tester,
    ) async {
      final services = inMemoryServices();
      await services.history.add(
        HistoryEntry(
          id: 'h1',
          toolId: _rot,
          at: _now.subtract(const Duration(days: 2)),
          summary: 'x',
          values: const {'input': 'alt'},
        ),
      );
      await pumpApp(tester, services: services);
      await _search(tester, 'rot13');
      await tester.tap(find.text('ROT-13').first);
      await tester.pumpAndSettle();
      await enter(tester, 'input', 'neu');
      await tester.tap(find.byTooltip('Copy to new tab'));
      await tester.pumpAndSettle();
      // Zurück zeigt die Treffer von eben: Der Suchtext bleibt.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Resume'), findsOneWidget); // ohne Zeit: Tab
      await tester.tap(find.byKey(const ValueKey('resume.$_rot')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('field:input')),
          matching: find.text('neu'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Zeilenmenü', () {
    testWidgets('kompakt: kein ⋮, Langdruck öffnet das Sheet', (tester) async {
      await pumpApp(tester);
      await _search(tester, 'rot13');
      expect(find.byKey(const ValueKey('tool.menu.$_rot')), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
      await tester.longPress(find.byKey(const ValueKey('tool.$_rot')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tool.menu.new_tab')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tool.menu.new_tab')));
      await tester.pumpAndSettle();
      // Neuer, leerer Tab ist offen und wird gezeigt.
      expect(find.byKey(const ValueKey('field:input')), findsOneWidget);
    });

    testWidgets('breit: Aktionen als offene Spalte, kein ⋮, kein Langdruck', (
      tester,
    ) async {
      final services = await pumpApp(tester, size: const Size(1200, 1000));
      await _search(tester, 'rot13');
      expect(find.byIcon(Icons.more_vert), findsNothing);
      expect(find.byKey(const ValueKey('tool.menu.new_tab')), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('tool.$_rot')),
          matching: find.byKey(const ValueKey('tool.menu.favorite')),
        ),
      );
      await tester.pumpAndSettle();
      expect(services.favorites.contains(_rot), isTrue);
    });
  });

  testWidgets('Textskala 3.0 bei 360 dp: Zeile mit Pille läuft nicht über', (
    tester,
  ) async {
    setSurface(tester, const Size(360, 800));
    final tool = toolDefinitions.firstWhere((t) => t.id == _rot);
    await tester.pumpWidget(
      AppScope(
        locale: 'de',
        themeMode: ThemeMode.light,
        fontLevel: FontSizeLevel.medium,
        onLocaleChanged: (_) {},
        onThemeChanged: (_) {},
        onFontLevelChanged: (_) {},
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(3.0)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ToolTile(
                tool: tool,
                locale: 'de',
                onTap: () {},
                info: ToolTileInfo(
                  resume: ToolResume(
                    label: 'Fortsetzen · vor 59 min',
                    onResume: () {},
                  ),
                  actions: [
                    ToolTileAction(
                      id: 'a',
                      label: 'In neuem Tab öffnen',
                      icon: Icons.add,
                      onSelected: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
