// Die App startet mit einer Adresse (NAV-002 bis NAV-005, NAV-008, NAV-010).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/app/locations.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

/// Startet wie `main()`: Pfad von der Plattform, Hash-Link vorab gelesen.
Future<void> _start(
  WidgetTester tester,
  String address, {
  AppServices? services,
}) async {
  final uri = Uri.parse('https://gcwizard.net$address');
  tester.platformDispatcher.defaultRouteNameTestValue = uri.hasQuery
      ? '${uri.path}?${uri.query}'
      : uri.path;
  addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  setSurface(tester, const Size(500, 1500));
  await preloadViews(tester);
  await tester.pumpWidget(
    GcWizardApp(
      services: services ?? inMemoryServices(),
      startLocation: startLocationOf(uri),
    ),
  );
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Tool-Link öffnet das Tool mit Eingabe, ohne Tab', (
    tester,
  ) async {
    await _start(tester, '/tool/rotation_rot13?input=Hello');
    expect(find.text('Uryyb'), findsWidgets);
    expect(locationOf(tester), '/tool/rotation_rot13?input=Hello');
  });

  testWidgets('alter Hash-Link öffnet das Tool mit Eingabe', (tester) async {
    await _start(tester, '/#/rot13?input=Hello');
    expect(find.text('ROT-13'), findsWidgets);
    expect(find.text('Uryyb'), findsWidgets);
    expect(locationOf(tester), '/tool/rotation_rot13?input=Hello');
  });

  testWidgets('alter Link eines Familienmitglieds', (tester) async {
    await _start(tester, '/#/fibonacci_numbersequence_nth?position=11');
    expect(find.text('55'), findsWidgets);
    expect(
      locationOf(tester),
      '/tool/numbersequence_nth/fibonacci?position=11',
    );
  });

  testWidgets('unbekannte ID: /404 mit Suche, kein Fehlerdialog', (
    tester,
  ) async {
    await _start(tester, '/#/gibt_es_nicht');
    expect(locationOf(tester), '/404');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Page not found'), findsOneWidget);
    expect(find.text('ROT-13'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('search')), 'rot');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROT-13').first);
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/tool/rotation_rot13');
  });

  testWidgets('/404: Knopf führt zur Startseite', (tester) async {
    await _start(tester, '/a/b/c');
    await tester.tap(find.byKey(const ValueKey('not_found.home')));
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/');
    expect(find.text('Page not found'), findsNothing);
  });

  testWidgets('/settings: gespeicherte Werte, Zurück zur Startseite', (
    tester,
  ) async {
    final storage = InMemoryKeyValueStore();
    await storage.writeString('v1/settings/history.keep_days', '12');
    await _start(
      tester,
      '/settings',
      services: inMemoryServices(storage: storage),
    );
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(tester), '/');
  });

  testWidgets('/group/<id>: Zurück zur Kategorie, dann zu Tools', (
    tester,
  ) async {
    await _start(tester, '/group/letter_codes');
    expect(find.text('Letter codes'), findsOneWidget);
    expect(find.byKey(const ValueKey('tool.quadratic_equation')), findsNothing);
    for (final parent in ['/category/cryptography', '/tools']) {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(locationOf(tester), parent);
    }
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('_tab zeigt den gespeicherten Tab, unbekannt = leeres Tool', (
    tester,
  ) async {
    final storage = InMemoryKeyValueStore();
    await storage.writeStringList('v1/tabs/index', ['t1']);
    await storage.writeString(
      'v1/tabs/t1',
      '{"v":2,"data":{"frames":[{"toolId":"rotation_rot13",'
          '"values":{"input":"Hello"}}]}}',
    );
    final services = inMemoryServices(storage: storage);
    await _start(tester, '/tool/rotation_rot13?_tab=t1', services: services);
    expect(find.text('Hello'), findsWidgets);
    expect(locationOf(tester), '/tool/rotation_rot13?_tab=t1');

    await visit(tester, '/tool/rotation_rot13?_tab=fremd');
    expect(find.text('Hello'), findsNothing);
    expect(find.text('ROT-13'), findsWidgets);
  });

  testWidgets('_resume lädt den letzten Stand ohne Tab', (tester) async {
    final services = inMemoryServices();
    await services.history.add(
      HistoryEntry(
        id: 'h1',
        toolId: 'rotation_rot13',
        at: DateTime(2026),
        summary: 'Hello',
        values: const {'input': 'Hello'},
      ),
    );
    await _start(tester, '/tool/rotation_rot13?_resume=1', services: services);
    expect(find.text('Uryyb'), findsWidgets);
    expect(locationOf(tester), '/tool/rotation_rot13?_resume=1');
  });
}
