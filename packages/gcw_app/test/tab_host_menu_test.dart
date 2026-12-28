// Menü als fünftes Ziel der unteren Leiste (ADR-0049 Nr. 5, NAV-033, UI-016).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/tab_host.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

NavigationBar _bar(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar));

void main() {
  test('Standard laut ADR-0049: Menü unten', () {
    expect(menuInNavigationBar, isTrue);
  });

  testWidgets(
    'fünf Ziele; „Menü“ öffnet das Sheet und ändert die Auswahl nicht',
    (tester) async {
      await pumpApp(tester);
      expect(_bar(tester).destinations, hasLength(5));
      for (final label in ['Start', 'Tools', 'Favorites', 'Tabs', 'Menu']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      await tester.tap(find.byKey(const ValueKey('nav.menu.bar')));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(_bar(tester).selectedIndex, AppDestination.start.index);
      // Kein zweites ⋮ oben, solange die Leiste das Menü trägt.
      expect(find.byIcon(Icons.more_vert), findsNothing);
    },
  );

  testWidgets('„Tabs“ öffnet ein Sheet, die Auswahl bleibt', (tester) async {
    await pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tools'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tabs'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tabs.sheet')), findsOneWidget);
    expect(_bar(tester).selectedIndex, AppDestination.tools.index);
  });

  testWidgets('Rückfall: Menü oben, vier Ziele unten', (tester) async {
    setSurface(tester, const Size(500, 1500));
    await tester.pumpWidget(
      PrototypeApp(services: inMemoryServices(), menuInBar: false),
    );
    await tester.pumpAndSettle();
    expect(_bar(tester).destinations, hasLength(4));
    expect(find.byTooltip('Menu'), findsOneWidget);
  });

  for (final locale in ['en', 'de']) {
    testWidgets('360 dp, Textskala 3.0, $locale: fünf Ziele ohne Überlauf', (
      tester,
    ) async {
      final services = inMemoryServices();
      await services.storage.writeString('v1/settings/locale', locale);
      tester.platformDispatcher.textScaleFactorTestValue = 3.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, services: services, size: const Size(360, 800));
      expect(tester.takeException(), isNull); // kein RenderFlex-Überlauf
      expect(_bar(tester).destinations, hasLength(5));
      final labels = locale == 'de'
          ? ['Start', 'Werkzeuge', 'Favoriten', 'Tabs', 'Menü']
          : ['Start', 'Tools', 'Favorites', 'Tabs', 'Menu'];
      for (final label in labels) {
        expect(find.text(label), findsWidgets);
      }
      // Jedes Ziel bleibt antippbar (liegt im sichtbaren Bereich).
      await tester.tap(find.byKey(const ValueKey('nav.menu.bar')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
