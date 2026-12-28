// App-Seiten `/clipboard` und `/about` (NAV-002, ui:APP-171/174/175).
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/about_page.dart';
import 'package:gcw_app/src/services.dart';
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

/// Einträge `id-1` … in dieser Reihenfolge kopiert; der letzte ist der neueste.
Future<AppServices> _copied(List<String> texts) async {
  final services = inMemoryServices();
  for (final text in texts) {
    await services.clipboard.add(text);
  }
  return services;
}

void main() {
  group('Zwischenablage', () {
    Future<List<String>> texts(AppServices services) async => [
      for (final e in await services.clipboard.load()) e.text,
    ];

    testWidgets('ändern, abbrechen, löschen', (tester) async {
      final services = await _copied(['alt', 'neu']);
      await pumpApp(tester, services: services);
      await visit(tester, '/clipboard');
      expect(find.text('01.01.2026, 00:00'), findsNWidgets(2));
      expect(find.textContaining('older than 7 days'), findsOneWidget);

      await _tap(tester, _key('clipboard.id-1'));
      await tester.enterText(_key('clipboard.text'), 'verworfen');
      await _tap(tester, _key('clipboard.cancel'));
      expect(await texts(services), ['neu', 'alt']);

      await _tap(tester, _key('clipboard.id-1'));
      await tester.enterText(_key('clipboard.text'), '');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(_key('clipboard.save')).onPressed,
        isNull,
      );
      await tester.enterText(_key('clipboard.text'), 'geändert');
      await tester.pump();
      await _tap(tester, _key('clipboard.save'));
      expect(await texts(services), ['neu', 'geändert']);

      await _tap(tester, _key('clipboard.delete.id-2'));
      expect(await texts(services), ['geändert']);
    });

    testWidgets('„Alle löschen“ fragt vorher', (tester) async {
      final services = await _copied(['a', 'b']);
      await pumpApp(tester, services: services);
      await visit(tester, '/clipboard');
      await _tap(tester, _key('clipboard.clear'));
      await _tap(tester, find.text('Cancel'));
      expect(await texts(services), hasLength(2));
      await _tap(tester, _key('clipboard.clear'));
      await _tap(tester, _key('clipboard.confirm.ok'));
      expect(await texts(services), isEmpty);
      expect(find.textContaining('app clipboard is empty'), findsOneWidget);
      expect(_key('clipboard.clear'), findsNothing);
    });

    testWidgets('aus dem Feld eines Tools und zurück; die Eingabe bleibt', (
      tester,
    ) async {
      // Viele Einträge: Das Sheet rollt, der Knopf bleibt erreichbar.
      final services = await _copied([for (var i = 0; i < 60; i++) 'T$i']);
      await pumpApp(tester, services: services, size: const Size(360, 640));
      await visit(tester, '/tool/rotation_rot13');
      await enter(tester, 'input', 'abc');
      await tester.pumpAndSettle();
      tester
          .state<EditableTextState>(find.byType(EditableText).first)
          .showToolbar();
      await tester.pumpAndSettle();
      // Bei schmalem Bildschirm steht der Eintrag im Überlauf der Leiste.
      if (find.text('Clipboard…').evaluate().isEmpty) {
        await _tap(tester, find.byIcon(Icons.more_vert).last);
      }
      await _tap(tester, find.text('Clipboard…'));
      expect(tester.takeException(), isNull);
      await _tap(tester, _key('gcw_clipboard.edit'));
      expect(locationOf(tester), '/clipboard');
      await _tap(tester, find.byType(BackButton));
      expect(locationOf(tester), startsWith('/tool/rotation_rot13'));
      expect(
        find.descendant(of: _key('field:input'), matching: find.text('abc')),
        findsOneWidget,
      );
    });

    testWidgets('über die Einstellungen', (tester) async {
      await pumpApp(tester);
      await visit(tester, '/settings');
      await _tap(tester, _key('settings.clipboard'));
      expect(locationOf(tester), '/clipboard');
      await _tap(tester, find.byType(BackButton));
      expect(locationOf(tester), '/settings');
    });
  });

  group('Über GC Wizard', () {
    testWidgets('aus dem Menü; Links öffnen, Fehler wird gemeldet', (
      tester,
    ) async {
      final opened = <String>[];
      var works = true;
      await pumpApp(
        tester,
        services: inMemoryServices(
          openUrl: (url) async {
            opened.add('$url');
            return works;
          },
        ),
      );
      await _tap(tester, _key('nav.menu.bar'));
      await _tap(tester, _key('menu.about'));
      expect(locationOf(tester), '/about');
      await _tap(tester, _key('about.source'));
      expect(opened, ['https://codeberg.org/GCWizard/GCWizard']);
      expect(find.byType(SnackBar), findsNothing);
      works = false;
      await _tap(tester, _key('about.website'));
      expect(find.textContaining('could not be opened'), findsOneWidget);
    });

    testWidgets('Team und Danksagungen', (tester) async {
      await pumpApp(tester);
      await visit(tester, '/about');
      await tester.scrollUntilVisible(_key('about.team'), 200);
      expect(find.textContaining("Mark 'S-Man42' Lorenz"), findsWidgets);
      await tester.scrollUntilVisible(_key('about.not_for_nazis'), 200);
      expect(
        find.textContaining('Not for nazis, racists and fascists!'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(find.text('Testers'), 200);
      expect(find.textContaining('j2kun, JanRei'), findsOneWidget);
    });

    test('Version und Build, fehlende Teile entfallen', () {
      expect(versionLabel('en', '4.0.0', '383'), 'Version 4.0.0 · Build 383');
      expect(versionLabel('en', '4.0.0', ''), 'Version 4.0.0');
      expect(versionLabel('en', null, null), '');
    });

    testWidgets('Lizenzen nennen beide Schriften', (tester) async {
      registerFontLicenses();
      await tester.runAsync(() async {
        final texts = {
          await for (final entry in LicenseRegistry.licenses)
            for (final name in entry.packages)
              name: entry.paragraphs.map((p) => p.text).join('\n'),
        };
        for (final font in ['Noto Sans', 'Courier Prime']) {
          expect(texts[font], contains('SIL Open Font License'));
        }
      });
    });
  });

  testWidgets('360 dp und Textskala 3.0: kein Überlauf', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = await _copied(['x' * 500]);
    await pumpApp(tester, services: services, size: const Size(360, 640));
    for (final page in ['/about', '/clipboard']) {
      await visit(tester, page);
      expect(tester.takeException(), isNull, reason: page);
    }
    // Der Hinweis füllt so den ganzen Bildschirm.
    await tester.scrollUntilVisible(_key('clipboard.id-1'), 200);
    await _tap(tester, _key('clipboard.id-1'));
    expect(tester.takeException(), isNull);
  });
}
