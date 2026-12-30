// Test-Harness für UI-Tests (TEST-005, Q2, Szenario 12).
//
// Zwei Wege, je nach Frage:
// - `pumpTool`: **eine** Tool-Seite ohne Rahmen. Schnell, für „funktioniert
//   dieses Tool in der Oberfläche?“. Das ist der Regelfall für Tool-Autoren.
// - `pumpApp`: die ganze App mit Rahmen, Tabs und Speicher. Für Rahmen-,
//   Navigations- und Persistenztests.
//
// Beide nutzen `inMemoryServices()`: kein Gerät, kein echtes Dateisystem,
// feste Uhr und fortlaufende IDs – jeder Lauf ist gleich.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_app/src/l10n.dart';
import 'package:gcw_app/src/language_choice.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/theme.dart';
import 'package:gcw_app/src/tool_page.dart';
import 'package:gcw_app/src/ui_kit/gcw_grouped_list.dart';
import 'package:gcw_app/src/views/custom_views.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'test_services.dart';

/// Feste Testfläche in logischen Pixeln (DPR 1). Standard: compact.
void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Lädt die Views und Maler aller Tools vorab (ADR-0051).
///
/// Im Betrieb lädt die Tool-Seite ihre View selbst und zeigt bis dahin einen
/// Platzhalter. Im Widget-Test laufen Futures aus `loadLibrary()` aber im
/// echten Ereignis-Loop, den `pumpAndSettle` nicht antreibt. Darum lädt der
/// Test-Rahmen vorab (`runAsync`); den Platzhalter prüft ein eigener Test mit
/// steuerbarem Lader. Ladefehler bleiben hier still: Die Seite meldet sie.
///
/// Beobachtung (Flutter 3.50.1, VM-Test): Wurde einmal ein `deferred`-Modul
/// im echten Loop geladen, kommen spätere `loadLibrary()` im gefälschten
/// Loop nicht mehr an (z. B. die deutschen Texte). Darum lädt der Rahmen
/// **alle** deferred Teile vorab: Views, Maler und Sprachen.
Future<void> preloadViews(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final locale in supportedLocales) {
      await ensureLocale(locale);
    }
    for (final definition in toolDefinitions) {
      try {
        await ensureCustomView(definition);
        await ensureSymbolPainter(definition);
      } on Object {
        continue;
      }
    }
  });
}

/// Wartet, bis die App sich nach einer `DataChange` neu aufgebaut hat.
Future<void> settleDataChange(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

/// Startet die ganze App.
Future<AppServices> pumpApp(
  WidgetTester tester, {
  Size size = const Size(500, 1500),
  AppServices? services,
}) async {
  setSurface(tester, size);
  await preloadViews(tester);
  final used = services ?? inMemoryServices();
  await tester.pumpWidget(GcWizardApp(services: used));
  await tester.pumpAndSettle();
  return used;
}

/// Zeigt genau eine Tool-Seite, wie der Rahmen sie zeigen würde.
Future<void> pumpTool(
  WidgetTester tester,
  String id, {
  Map<String, Object?> values = const {},
  AppServices? services,
  String locale = 'en',
  ToolSession? session,

  /// Ein Tool nur für den Test statt des Tools mit der Kennung [id].
  ToolEntry? entry,
  Size size = const Size(500, 1400),
  double textScale = 1.0,
  Future<void> Function(OpenToolAction action)? onOpenTool,
}) async {
  setSurface(tester, size);
  await preloadViews(tester);
  final used = services ?? inMemoryServices();
  final shown = entry ?? await used.loadTool(id);
  await tester.pumpWidget(
    AppScope(
      locale: locale,
      themeMode: ThemeMode.light,
      fontLevel: FontSizeLevel.medium,
      onLocaleChanged: (_) {},
      onThemeChanged: (_) {},
      onFontLevelChanged: (_) {},
      sounds: used.sounds,
      child: MaterialApp(
        // Eigene Views dürfen Farben aus `GcwTokens` benutzen.
        theme: buildTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ToolPage(
            onOpenTool: onOpenTool,
            entry: shown,
            services: used,
            initialValues: values,
            session: session,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Öffnet ein Tool aus der gezeigten Liste. Rollt erst hin: Die Liste baut nur
/// sichtbare Zeilen, und mit jedem neuen Tool rutschen die anderen nach unten.
Future<void> openFromList(WidgetTester tester, String title) async {
  final row = find.text(title);
  if (row.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      row,
      500,
      maxScrolls: 200,
      // Die Liste selbst; ihr Kopf kann eigens scrollen (UIX-SCR-012).
      scrollable: find
          .descendant(
            of: find.byWidgetPredicate((w) => w is GcwGroupedList),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  // Gebaut heißt noch nicht sichtbar: Die Zeile kann unter der Leiste liegen.
  await tester.ensureVisible(row.first);
  await tester.pumpAndSettle();
  await tester.tap(row.first);
  await tester.pumpAndSettle();
}

/// Text in ein Feld schreiben (Schlüssel `field.<id>`).
Future<void> enter(WidgetTester tester, String fieldId, String text) =>
    tester.enterText(find.byKey(ValueKey('field:$fieldId')), text);

/// „Berechnen“ drücken und warten, bis alles fertig ist.
///
/// Unter `manual` gibt es den Knopf. Unter `auto` rechnet die Seite live,
/// 250 ms nach der letzten Eingabe (RUN-021); dann wird nur gewartet.
Future<void> run(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('run'));
  if (button.evaluate().isNotEmpty) {
    await tester.tap(button);
  } else {
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

/// Wechselt die Richtung eines Codec-Tools mit eigener Beschriftung. In Tests
/// ist die Schrift breit, darum ist der Umschalter hier oft ein Auswahlfeld.
Future<void> chooseDirection(WidgetTester tester, String label) async {
  final picker = find.byKey(const ValueKey('gcw_choice.picker'));
  if (!tester.any(find.text(label))) {
    await tester.tap(picker.first);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Eine Auswahl in einem Dropdown-Feld treffen (Beschriftung der Option).
Future<void> choose(WidgetTester tester, String fieldId, String label) async {
  await tester.tap(
    find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('field:$fieldId'),
        )
        .first,
  );
  await tester.pumpAndSettle();
  // Lange Listen rollen erst zum Eintrag.
  await tester.ensureVisible(find.text(label).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Simuliert die Systemzwischenablage (Kopieren-Knöpfe rufen `Clipboard.setData`).
/// Gibt den zuletzt gesetzten Text über [read] zurück.
String? Function() mockSystemClipboard(WidgetTester tester) {
  String? system;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        system = (call.arguments as Map)['text'] as String?;
      }
      if (call.method == 'Clipboard.getData') return {'text': system};
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return () => system;
}

/// Wählt in der offenen Sprachwahl die Sprache mit dem Eintrag [label].
Future<void> chooseLanguage(WidgetTester tester, String label) async {
  final choice = find.byType(LanguageChoice);
  // In die Mitte: Am Rand rollt die Seite beim Antippen noch ein Stück, und
  // Rollen schließt das Menü.
  await Scrollable.ensureVisible(tester.element(choice), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: choice, matching: find.byType(TextField)),
  );
  await tester.pumpAndSettle();
  final entry = find.widgetWithText(MenuItemButton, label).last;
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
}
