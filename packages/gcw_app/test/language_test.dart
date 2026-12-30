// Sprachen aus den Übersetzungsdateien und ihre Wahl (L10N-008, -010, -020).
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_app/src/language_choice.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart' hide Locale;

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  void system(WidgetTester tester, List<Locale> locales) {
    tester.platformDispatcher.localesTestValue = locales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  testWidgets('ohne Wahl gilt die erste bekannte Sprache des Systems', (
    tester,
  ) async {
    system(tester, const [Locale('xx'), Locale('es', 'MX'), Locale('de')]);
    final services = inMemoryServices();
    await pumpApp(tester, services: services);
    await visit(tester, '/settings');
    expect(find.text(tr('es', 'settings')), findsWidgets);
    expect(await services.storage.readString('v1/settings/locale'), isNull);
  });

  testWidgets('unbekannte Systemsprache: Englisch', (tester) async {
    system(tester, const [Locale('xx')]);
    await pumpApp(tester);
    await visit(tester, '/settings');
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('Wahl wird gespeichert, „System“ nimmt sie zurück', (
    tester,
  ) async {
    final services = inMemoryServices();
    await pumpApp(tester, services: services);
    await visit(tester, '/settings');
    await chooseLanguage(tester, languageLabel('nl'));
    expect(await services.storage.readString('v1/settings/locale'), 'nl');
    expect(find.text(tr('nl', 'settings')), findsWidgets);

    await chooseLanguage(tester, tr('nl', 'settings.language_system'));
    expect(await services.storage.readString('v1/settings/locale'), isNull);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('Sprachwahl aus dem Menü', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('nav.menu.bar')));
    await tester.pumpAndSettle();
    final item = find.text('Language');
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
    await chooseLanguage(tester, 'Deutsch');
    expect(find.text('Schließen'), findsOneWidget);
  });

  test('fehlt ein Text, steht der englische da', () {
    final missing = englishTexts.keys.firstWhere(
      (key) => tr('da', key) == englishTexts[key],
    );
    expect(tr('da', missing), isNotEmpty);
    expect(languageLabel('de'), 'Deutsch');
    expect(languageLabel('da'), startsWith('Dansk ('));
  });
}
