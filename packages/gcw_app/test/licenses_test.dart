// Quellen und Lizenzen auf der Tool-Seite (TOOL-017, UIX-SCR-005).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_license_list.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

const _button = ValueKey('tool_info_licenses');
const _page = 'https://creativecommons.org/licenses/by-sa/4.0/deed.de';

Future<void> _open(
  WidgetTester tester, {
  required bool works,
  List<Uri>? opened,
  double textScale = 1,
}) async {
  await pumpTool(
    tester,
    'symboltables_adlam',
    locale: 'de',
    services: inMemoryServices(
      openUrl: (url) async {
        opened?.add(url);
        return works;
      },
    ),
    size: const Size(360, 800),
    textScale: textScale,
  );
  await tester.tap(find.byKey(const ValueKey('tool_info')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(_button));
  await tester.tap(find.byKey(_button));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sheet zeigt Art, Angaben und öffnet Seite und Archivstand', (
    tester,
  ) async {
    final opened = <Uri>[];
    await _open(tester, works: true, opened: opened);
    expect(find.textContaining('Lizenzen: '), findsOneWidget);
    expect(find.text('Recherche: Webartikel'), findsOneWidget);
    expect(find.text('de.wikipedia.org and contributors'), findsOneWidget);

    await tester.tap(find.text('Creative Commons CC BY-SA 4.0'));
    await tester.tap(find.text('Web Archive'));
    await tester.pumpAndSettle();
    expect(opened.map((u) => '$u'), [
      _page,
      'https://web.archive.org/web/20240718115628/$_page',
    ]);
    expect(find.text('Der Link konnte nicht geöffnet werden.'), findsNothing);
  });

  testWidgets('Link geht nicht auf: Hinweis mit Adresse zum Kopieren', (
    tester,
  ) async {
    await _open(tester, works: false);
    await tester.tap(find.text('Creative Commons CC BY-SA 4.0'));
    await tester.pumpAndSettle();
    expect(find.text('Der Link konnte nicht geöffnet werden.'), findsOneWidget);
    expect(find.text(_page), findsOneWidget);
  });

  testWidgets('doppelte Schrift: passt aufs kleine Handy', (tester) async {
    await _open(tester, works: true, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ohne Quellen keine Zeile', (tester) async {
    await pumpTool(tester, 'quadratic_equation');
    await tester.tap(find.byKey(const ValueKey('tool_info')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tool_info_manual')), findsOneWidget);
    expect(find.byKey(_button), findsNothing);
  });

  testWidgets('jede Art hat Symbol und Zeilen', (tester) async {
    setSurface(tester, const Size(500, 3000));
    const url = 'https://example.org';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GcwLicenseList(
              const [
                ToolLicenseOfflineBook(author: 'a', title: 't'),
                ToolLicenseOnlineBook(author: 'a', title: 't', sourceUrl: url),
                ToolLicenseOfflineArticle(author: 'a', title: 't'),
                ToolLicenseOnlineArticle(
                  author: 'a',
                  title: 't',
                  sourceUrl: url,
                ),
                ToolLicenseCodeLibrary(author: 'a', title: 't', sourceUrl: url),
                ToolLicensePortedCode(author: 'a', title: 't'),
                ToolLicenseImage(author: 'a', title: 't', sourceUrl: url),
                ToolLicenseFont(author: 'a', title: 't', sourceUrl: url),
                ToolLicenseAPI(author: 'a', title: 't', sourceUrl: url),
                ToolLicenseFile(author: 'a', title: 't', sourceUrl: url),
                ToolLicensePrivatePermission(),
              ],
              locale: 'en',
              onOpenUrl: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(find.byType(Card), findsNWidgets(11));
    expect(find.text('Granted by the author'), findsOneWidget);
    expect(find.textContaining('license.'), findsNothing);
  });
}
