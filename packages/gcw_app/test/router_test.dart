// Adressen und Zustand laufen in beide Richtungen (NAV-001, NAV-002, NAV-008).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/app/locations.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  String? redirect(String location) =>
      redirectOf(toolDefinitions, Uri.parse(location));

  test('gültige Adressen bleiben', () {
    for (final location in [
      '/',
      '/tools',
      '/tools/all',
      '/welcome',
      '/favorites',
      '/settings',
      '/clipboard',
      '/about',
      '/tabs',
      '/404',
      '/group/letter_codes',
      '/category/symbol_tables',
      '/tool/quadratic_equation?a=6',
      '/tool/numbersequence_nth/fibonacci?position=10',
    ]) {
      expect(redirect(location), isNull, reason: location);
    }
  });

  test('alte IDs und Altform ohne /tool', () {
    expect(redirect('/tool/rot13?input=a%20b'), contains('rotation_rot13'));
    expect(redirect('/rot13?input=abc'), '/tool/rotation_rot13?input=abc');
    expect(redirect('/rotation_rot13'), '/tool/rotation_rot13');
    expect(
      redirect('https://gcwizard.net/tool/quadratic_equation?a=6%2B1'),
      '/tool/quadratic_equation?a=6%2B1',
    );
    expect(
      redirect('/tool/QUADRATIC_EQUATION?_tab=t1'),
      '/tool/quadratic_equation?_tab=t1',
    );
    expect(
      redirect('/numbersequence_nth_primes?position=4'),
      '/tool/numbersequence_nth/primes?position=4',
    );
  });

  test('Unbekanntes führt zu /404', () {
    for (final location in [
      '/x',
      '/tool',
      '/tool/x',
      '/tool/quadratic_equation/x',
      '/group/x',
      '/category/x',
      '/tools/x',
      '/a/b/c',
    ]) {
      expect(redirect(location), '/404', reason: location);
    }
  });

  test('keine Tool-ID verdeckt eine App-Seite', () {
    for (final page in [
      'tool',
      'tools',
      'favorites',
      'group',
      'category',
      'settings',
      'clipboard',
      'about',
      'tabs',
      'search',
      'welcome',
    ]) {
      expect(resolveTool(toolDefinitions, page), isNull, reason: page);
    }
  });

  test('go_router nur in lib/app/ (NAV-001)', () {
    final root = Directory('lib').existsSync() ? 'lib' : 'gcw_app/lib';
    final users = [
      for (final file in Directory(root).listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains("import 'package:go_router"))
          file.path.replaceAll(r'\', '/'),
    ];
    expect(users, ['$root/app/router.dart']);
  });

  testWidgets('Adresse folgt Zielen, Tool, Tab und Zurück', (tester) async {
    await pumpApp(tester);
    expect(locationOf(tester), '/');
    await _tap(tester, find.text('Tools').last);
    expect(locationOf(tester), '/tools');
    await _tap(tester, find.byKey(const ValueKey('tools.all')));
    expect(locationOf(tester), '/tools/all');
    await openFromList(tester, 'ROT-13');
    expect(locationOf(tester), '/tool/rotation_rot13');
    await _tap(tester, find.byTooltip('Copy to new tab'));
    expect(
      locationOf(tester),
      matches(RegExp(r'^/tool/rotation_rot13\?_tab=.+$')),
    );
    await _tap(tester, find.byType(BackButton));
    expect(locationOf(tester), '/tools/all');
  });

  testWidgets('Zurück im Browser: Tab behält seine Eingabe', (tester) async {
    await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await _tap(tester, find.byTooltip('Copy to new tab'));
    final tab = locationOf(tester);
    await visit(tester, '/favorites');
    expect(find.byKey(const ValueKey('field:input')), findsNothing);
    await visit(tester, tab);
    expect(find.text('Hello'), findsWidgets);
    expect(locationOf(tester), tab);
  });

  testWidgets('/tabs öffnet das Sheet über der jetzigen Ansicht (NAV-020)', (
    tester,
  ) async {
    final sheet = find.byKey(const ValueKey('tabs.sheet'));
    tester.platformDispatcher.defaultRouteNameTestValue = '/tabs';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await pumpApp(tester);
    expect(sheet, findsOneWidget);
    expect(locationOf(tester), '/');
    await visit(tester, '/tool/quadratic_equation?a=6');
    expect(sheet, findsNothing);
    await visit(tester, '/tabs');
    expect(sheet, findsOneWidget);
    expect(locationOf(tester), startsWith('/tool/quadratic_equation'));
    await _tap(tester, find.byKey(const ValueKey('tabs.new')));
    expect(sheet, findsNothing);
  });

  // Beim Start mit `/tabs` ist das Sheet offen, bevor die gespeicherte Sprache
  // geladen ist.
  testWidgets('offenes Tabs-Sheet folgt der Sprache', (tester) async {
    await pumpApp(tester);
    await visit(tester, '/tabs');
    expect(find.text('Close all'), findsOneWidget);
    final sheet = tester.element(find.byKey(const ValueKey('tabs.sheet')));
    AppScope.of(sheet).onLocaleChanged('de');
    await tester.pumpAndSettle();
    expect(find.text('Alle schließen'), findsOneWidget);
  });

  testWidgets('neue Adresse schließt Verlauf und Sheets', (tester) async {
    await pumpApp(tester);
    await _tap(tester, find.byTooltip('History'));
    expect(find.text('No saved states yet.'), findsOneWidget);
    await visit(tester, '/tool/quadratic_equation');
    expect(find.text('No saved states yet.'), findsNothing);
    expect(locationOf(tester), '/tool/quadratic_equation');
  });

  testWidgets('Einstellungen aus einem Tool: Eingabe bleibt', (tester) async {
    await pumpApp(tester);
    await openFromList(tester, 'ROT-13');
    await enter(tester, 'input', 'Hello');
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Menu'));
    await _tap(tester, find.text('Settings'));
    expect(locationOf(tester), '/settings');
    await _tap(tester, find.byType(BackButton).last);
    expect(locationOf(tester), '/tool/rotation_rot13');
    expect(find.text('Hello'), findsWidgets);
  });

  testWidgets('Tool öffnet Tool: Zurück im Browser zeigt das erste', (
    tester,
  ) async {
    await pumpApp(tester);
    const link = '/tool/alphabet_values?input=HAL';
    await visit(tester, link);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await enter(tester, 'input', 'BUS');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open in ROT-13'));
    await _tap(tester, find.text('Open in ROT-13'));
    expect(locationOf(tester), '/tool/rotation_rot13');
    await visit(tester, link);
    expect(find.text('BUS'), findsWidgets);
    expect(locationOf(tester), link);
  });
}
