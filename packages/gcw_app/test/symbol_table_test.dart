// `SymbolTableBody` (ADR-0047 Nr. 6, BODY-009/010) am Beispiel flag_lookup:
// Tabelle als Daten, `sortHook` (nach Name), `encodeHook` (Zwei-Buchstaben-Paare).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/tools/symbols/flag_lookup/painter.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

final _body =
    toolDefinitions.firstWhere((d) => d.id == 'flag_lookup').body
        as SymbolTableBody;

const _table =
    '[{"code":"DE","name":"Germany"},{"code":"FR","name":"France"},'
    '{"code":"AT","name":"Austria"}]';

Future<void> _pump(WidgetTester tester, {String? table = _table}) => pumpTool(
  tester,
  'flag_lookup',
  services: inMemoryServices(
    assets: InMemoryAssetSource(
      table == null ? <String, String>{} : {_body.tablePath: table},
    ),
  ),
);

void main() {
  test('flag_lookup ist ein SymbolTableBody mit Haken im Tool', () {
    final entry = toolEntries.firstWhere((e) => e.id == 'flag_lookup');
    expect(entry.definition.body, isA<SymbolTableBody>());
    expect(entry.tool, isA<HasSymbolHooks>());
  });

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
    // Textalternative zum Bild (Semantics direkt über dem Maler).
    final alt = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('symbols.painter')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(alt.properties.label, 'DE FR');
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('symbols.encoded'))).data,
      'DE FR', // der Text bleibt zusätzlich sichtbar
    );
  });

  test('Maler: Farbe hängt nur vom Code ab', () {
    expect(FlagStripPainter.hueOf('DE'), FlagStripPainter.hueOf('DE'));
    expect(FlagStripPainter.hueOf('DE'), isNot(FlagStripPainter.hueOf('FR')));
    for (final code in ['DE', 'FR', 'ZZ', '']) {
      expect(FlagStripPainter.hueOf(code), inInclusiveRange(0, 359));
    }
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
