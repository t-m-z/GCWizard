// `SymbolTableBody` (ADR-0047 Nr. 6, BODY-009/010) mit einer Tabelle nur für
// Tests, denn die Tabellen der App bringen Bilder mit: Tabelle als Daten,
// `sortHook` (nach Name), `encodeHook` (Zwei-Buchstaben-Paare), Maler.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/views/custom_views.dart';
import 'package:gcw_app/src/views/symbol_painter.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

// Der Name muss zu einer Tabelle mit Maler gehören; Daten, Haken und Maler
// kommen aus diesem Test.
const _id = 'symboltables_puzzle';

const _definition = ToolDefinition(
  id: _id,
  titleKey: 'tool.$_id',
  category: 'symbol_tables',
  body: SymbolTableBody(
    tablePath: 'flags.json',
    fields: [FieldSpec('code', 'input', TextFieldKind())],
  ),
);

const _table =
    '[{"code":"DE","name":"Germany"},{"code":"FR","name":"France"},'
    '{"code":"AT","name":"Austria"}]';

final _entry = ToolEntry(
  SymbolTableTool(
    _definition,
    SymbolTableHooks(
      sortHook: (entries) =>
          [...entries]..sort((a, b) => a.name.compareTo(b.name)),
      encodeHook: (text, table) => [
        for (final pair in RegExp('[A-Z]{2}').allMatches(text))
          ...table.where((e) => e.code == pair[0]),
      ],
    ),
  ),
);

final class _Painter extends SymbolPainterBuilder {
  const _Painter();

  @override
  Widget? build(BuildContext context, SymbolPaintRequest request) => Text(
    'gemalt: ${request.symbols.map((s) => s.name).join(', ')}',
    key: const ValueKey('symbols.painter'),
  );
}

Future<void> _pump(WidgetTester tester, {String? table = _table}) => pumpTool(
  tester,
  _id,
  entry: _entry,
  services: inMemoryServices(
    assets: InMemoryAssetSource(
      table == null ? <String, String>{} : {'flags.json': table},
    ),
  ),
);

void main() {
  setUp(() {
    resetViewCache();
    painterModuleLoader = (_) async => const _Painter();
  });
  tearDown(resetViewCache);

  testWidgets('Tabelle nach sortHook: nach Ländername, nicht nach Code', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('symbols.view')), findsOneWidget);
    final codes = [
      for (final chip in tester.widgetList<ActionChip>(find.byType(ActionChip)))
        (chip.key! as ValueKey<String>).value.split('.').last,
    ];
    expect(codes, ['AT', 'FR', 'DE']); // Austria, France, Germany
  });

  testWidgets('Tippen hängt den Code an; encodeHook bildet Paare', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('symbols.chip.DE')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('symbols.chip.FR')));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field:code')),
        matching: find.text('DEFR'),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('symbols.encoded'))).data,
      'DE FR',
    );
  });

  testWidgets('Maler (ADR-0051): Bild zur Symbolfolge, Textcodes bleiben', (
    tester,
  ) async {
    await _pump(tester);
    // Ohne Eingabe gibt es nichts zu malen.
    expect(find.byKey(const ValueKey('symbols.painter')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('symbols.chip.DE')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('symbols.chip.FR')));
    await tester.pump();
    expect(find.byKey(const ValueKey('symbols.painter')), findsOneWidget);
    expect(find.text('gemalt: Germany, France'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('symbols.encoded'))).data,
      'DE FR', // der Text bleibt zusätzlich sichtbar
    );
  });

  testWidgets('fehlende Tabelle: Formular bleibt, keine Tabellenansicht', (
    tester,
  ) async {
    await _pump(tester, table: null);
    expect(find.byKey(const ValueKey('symbols.view')), findsNothing);
    expect(find.byKey(const ValueKey('field:code')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
