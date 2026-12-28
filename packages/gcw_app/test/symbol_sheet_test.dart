// Maler der Bild-Tabellen (TL-53, BODY-014): eigene Anordnung der Symbole, mit
// Schalter zurück zur einfachen Folge.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/views/custom_views.dart';
import 'package:gcw_app/src/views/symbol_images.dart';
import 'package:gcw_app/src/views/symbol_sheet.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

const _sheet = ValueKey('symbols.painter');

/// Größe des Blatts zu [count] Symbolen in [columns] Spalten. Die Maße der
/// alten App, auf 100 je Spalte umgerechnet.
const _sizes = <String, List<({int count, int columns, Size size})>>{
  'color_honey': [
    (count: 4, columns: 1, size: Size(100, 96.225)),
    (count: 9, columns: 2, size: Size(200, 207.846)),
  ],
  'color_tokki': [
    (count: 4, columns: 1, size: Size(100, 100)),
    (count: 9, columns: 2, size: Size(200, 200)),
  ],
  'puzzle': [
    (count: 2, columns: 2, size: Size(200, 109.091)),
    (count: 3, columns: 2, size: Size(200, 200)),
  ],
  'stippelcode': [
    (count: 1, columns: 1, size: Size(100, 164.835)),
    (count: 3, columns: 2, size: Size(200, 309.991)),
  ],
  'tenctonese_cursive': [
    (count: 1, columns: 1, size: Size(100, 178.571)),
    (count: 3, columns: 2, size: Size(200, 357.143)),
  ],
};

/// Alle Bild-ZIPs der Tabelle, vorab gelesen.
AssetSource _assets(String key) {
  final folder = 'lib/tools/symbol_tables/$key/assets';
  return InMemoryAssetSource(const {}, {
    for (final file in Directory('../gcw_core/$folder').listSync())
      if (file is File && file.path.endsWith('.zip'))
        '$folder/${file.uri.pathSegments.last}': file.readAsBytesSync(),
  });
}

/// Das Dekodieren der Bilder läuft außerhalb der Testuhr.
Future<void> _untilSheet(WidgetTester tester) async {
  for (var i = 0; i < 100 && find.byKey(_sheet).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  setUp(resetViewCache);

  for (final MapEntry(:key, value: cases) in _sizes.entries) {
    testWidgets('$key: Schalter wechselt zwischen Blatt und Folge', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTool(
        tester,
        'symboltables_$key',
        services: inMemoryServices(assets: _assets(key)),
        size: const Size(390, 2400),
      );
      await enter(tester, 'input', 'ge*o');
      await tester.pumpAndSettle();
      await _untilSheet(tester);

      // Unbekannte Zeichen fehlen im Blatt; die Codes stehen als Text dabei.
      expect(find.byKey(_sheet), findsOneWidget);
      expect(find.text('G E O'), findsOneWidget);
      expect(find.semantics.byLabel('G E O'), findsOne);
      expect(find.byType(SymbolSequence), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.byKey(_sheet), findsNothing);
      expect(find.byType(SymbolSequence), findsOneWidget);
      handle.dispose();
    });

    testWidgets('$key: Maße des Blatts', (tester) async {
      final definition = toolDefinitions.firstWhere(
        (d) => d.id == 'symboltables_$key',
      );
      await tester.runAsync(() async {
        final painter =
            await ensureSymbolPainter(definition) as SymbolSheetPainter?;
        final archive = '$key${painter!.ownImages ? '_encryption' : ''}.zip';
        final bytes = await _assets(key)
            .loadBytes('lib/tools/symbol_tables/$key/assets/$archive');
        final image = await decodeImageFromList(
          readSymbolImages(bytes)['A.png']!,
        );
        for (final (:count, :columns, :size) in cases) {
          final sheet = painter.arrange(
            List.filled(count, image),
            columns: columns,
            width: 100.0 * columns,
          );
          expect(sheet.size.width, closeTo(size.width, 0.01));
          expect(sheet.size.height, closeTo(size.height, 0.01));
        }
        image.dispose();
      });
    });
  }

  testWidgets('kein Zeichen mit Symbol: die einfache Folge bleibt', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'symboltables_puzzle',
      services: inMemoryServices(assets: _assets('puzzle')),
      size: const Size(390, 2400),
    );
    await enter(tester, 'input', '*');
    await tester.pumpAndSettle();
    expect(find.byType(SymbolSequence), findsOneWidget);
  });
}
