// Beispieltext in mehreren Symboltabellen: auswählen, vergleichen, öffnen.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tool_tile.dart';
import 'package:gcw_app/src/views/symbol_images.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/location.dart';
import 'support/test_services.dart';

/// Liest vorab, weil echte Dateizugriffe im Widget-Test nie fertig werden.
AssetSource _assets(List<String> keys) => InMemoryAssetSource(const {}, {
  for (final key in keys)
    for (final file in ['$key.zip', 'logo.png'])
      'lib/tools/symbol_tables/$key/assets/$file': File(
        '../gcw_core/lib/tools/symbol_tables/$key/assets/$file',
      ).readAsBytesSync(),
});

Finder _key(String key) => find.byKey(ValueKey('symboltablesexamples.$key'));

int _images(String table) => find
    .descendant(of: _key('symbols.$table'), matching: find.byType(SymbolImage))
    .evaluate()
    .length;

Future<void> _pump(WidgetTester tester, Map<String, Object?> values) async {
  await pumpTool(
    tester,
    'symboltablesexamples',
    values: values,
    services: inMemoryServices(
      assets: _assets(['adlam', 'babylonian_numerals']),
    ),
  );
  await run(tester);
}

void main() {
  testWidgets('zeigt den Text nur in den gewählten Tabellen, ohne Lücken', (
    tester,
  ) async {
    await _pump(tester, {
      'input': 'A1?2',
      'tables': 'babylonian_numerals,adlam',
    });
    expect(find.text('2 of 372 symbol tables'), findsOneWidget);
    expect(find.byType(SymbolSequence), findsNWidgets(2));
    expect(_images('babylonian_numerals'), 2);
    expect(_images('adlam'), greaterThan(0));
    expect(_key('more'), findsNothing);

    await enter(tester, 'input', '€');
    await run(tester);
    expect(find.text('No symbol for this text'), findsNWidgets(2));
  });

  testWidgets('ohne Auswahl alle Tabellen, zwanzig auf einmal', (tester) async {
    // Der voreingestellte Text allein startet noch nichts.
    await _pump(tester, const {'input': 'ABC'});
    expect(find.text('All symbol tables'), findsOneWidget);
    Finder open() => find.byWidgetPredicate(
      (w) =>
          w is IconButton && '${w.key}'.contains('symboltablesexamples.open'),
    );
    expect(open(), findsNWidgets(20));
    await tester.ensureVisible(_key('more'));
    await tester.tap(_key('more'));
    await tester.pumpAndSettle();
    expect(open(), findsNWidgets(40));
  });

  testWidgets('Tabellen filtern, wählen und abwählen', (tester) async {
    await _pump(tester, const {'input': '1'});
    await tester.tap(_key('choose'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('filter'), 'babylon');
    await tester.pumpAndSettle();
    await tester.tap(_key('tile.babylonian_numerals'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 372 symbol tables'), findsWidgets);
    await tester.enterText(_key('filter'), 'adlam');
    await tester.pumpAndSettle();
    await tester.tap(_key('add'));
    await tester.pumpAndSettle();
    await tester.tap(_key('close'));
    await run(tester);
    expect(find.text('2 of 372 symbol tables'), findsOneWidget);
    expect(_images('babylonian_numerals'), 1);

    await tester.tap(_key('choose'));
    await tester.pumpAndSettle();
    await tester.tap(_key('clear'));
    await tester.pumpAndSettle();
    await tester.tap(_key('close'));
    await run(tester);
    expect(find.text('All symbol tables'), findsOneWidget);
  });

  testWidgets('öffnet eine Tabelle mit dem Text', (tester) async {
    await pumpApp(
      tester,
      services: inMemoryServices(assets: _assets(['babylonian_numerals'])),
    );
    await visit(tester, '/category/symbol_tables');
    // Steht ganz oben, vor allen Tabellen.
    final tile = find.byType(ToolTile).first;
    expect(tester.widget<ToolTile>(tile).tool.id, 'symboltablesexamples');
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await enter(tester, 'input', '12');
    await run(tester);
    await tester.tap(_key('choose'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('filter'), 'babylon');
    await tester.pumpAndSettle();
    await tester.tap(_key('tile.babylonian_numerals'));
    await tester.pumpAndSettle();
    await tester.tap(_key('close'));
    await run(tester);
    await tester.ensureVisible(_key('open.babylonian_numerals'));
    await tester.tap(_key('open.babylonian_numerals'));
    await tester.pumpAndSettle();
    expect(find.byType(SymbolGrid), findsOneWidget);
    expect(find.text('12'), findsWidgets);
  });
}
