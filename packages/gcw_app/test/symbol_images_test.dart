// Symboltabelle aus einem Bild-ZIP (BODY-009): antippen ergibt Text, Text
// ergibt Symbole. Die Dateien kommen aus den Tool-Ordnern des Kerns.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/views/symbol_images.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

/// Liest vorab, weil echte Dateizugriffe im Widget-Test nie fertig werden.
AssetSource _assets(String key, {String? archive}) {
  final path = 'lib/tools/symbol_tables/$key/assets/${archive ?? '$key.zip'}';
  return InMemoryAssetSource(const {}, {
    path: File('../gcw_core/$path').readAsBytesSync(),
  });
}

Future<void> _pump(
  WidgetTester tester,
  String key, {
  AssetSource? assets,
  Size size = const Size(500, 1400),
  double textScale = 1,
}) => pumpTool(
  tester,
  'symboltables_$key',
  services: inMemoryServices(assets: assets ?? _assets(key)),
  size: size,
  textScale: textScale,
);

String _text(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('field:input')),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

int _images(WidgetTester tester) => tester
    .widgetList(
      find.descendant(
        of: find.byType(SymbolSequence),
        matching: find.byType(Image),
      ),
    )
    .length;

void main() {
  testWidgets('Tippen schreibt Text und zeigt die Symbole', (tester) async {
    await _pump(tester, 'zamonian');
    expect(find.byType(SymbolSequence), findsNothing);
    await _tap(tester, 'symbols.tile.1.png');
    await _tap(tester, 'symbols.tile.7.png');
    expect(_text(tester), '17');
    expect(_images(tester), 2);
  });

  testWidgets('Zamonische Zahlen: Symbole der Oktalzahl', (tester) async {
    await pumpTool(
      tester,
      'zamoniannumbers',
      services: inMemoryServices(assets: _assets('zamonian')),
      size: const Size(500, 1400),
    );
    await enter(tester, 'number', '8');
    await tester.pumpAndSettle();
    expect(_images(tester), 2);
    expect(find.byType(SymbolGrid), findsNothing);
    // Beim Entschlüsseln tippt man die Symbole an.
    await tester.tap(find.text('Decode'));
    await tester.pumpAndSettle();
    await _tap(tester, 'symbols.tile.1.png');
    await _tap(tester, 'symbols.tile.7.png');
    expect(_images(tester), 2);
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('lange Namen stehen ganz da, auf Deutsch übersetzt', (
    tester,
  ) async {
    await pumpTool(
      tester,
      'symboltables_gc_attributes_meaning',
      locale: 'de',
      services: inMemoryServices(
        assets: _assets('gc_attributes_meaning', archive: 'gc_attributes.zip'),
      ),
      size: const Size(390, 5000),
    );
    final label = find.text('HUNDE ERLAUBT');
    expect(label, findsOneWidget);
    expect(tester.widget<Text>(label).overflow, isNull);
  });

  testWidgets('Knöpfe: Leerzeichen anfügen, letztes Zeichen löschen', (
    tester,
  ) async {
    await _pump(tester, 'zamonian');
    await _tap(tester, 'symbols.tile.1.png');
    await _tap(tester, 'symbols.space');
    expect(_text(tester), '1 ');
    await _tap(tester, 'symbols.backspace');
    expect(_text(tester), '1');
  });

  testWidgets('Text eingeben: Symbole, Lücke für Unbekanntes', (tester) async {
    await _pump(tester, 'zamonian');
    await enter(tester, 'input', '10x');
    await tester.pumpAndSettle();
    expect(_images(tester), 2);
    // Drei gleich breite Plätze, der letzte ohne Bild.
    final places = tester.widget<Wrap>(
      find.descendant(
        of: find.byType(SymbolSequence),
        matching: find.byType(Wrap),
      ),
    );
    expect(places.children, hasLength(3));
  });

  testWidgets('jedes Symbol ist ein Knopf mit seinem Text (Vorlesen)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, 'zamonian');
    expect(
      find.semantics.byLabel('7').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('große Tabelle auf schmalem Handy mit großer Schrift', (
    tester,
  ) async {
    await _pump(
      tester,
      'trafficsigns_germany',
      size: const Size(360, 800),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SymbolGrid), findsOneWidget);
  });

  testWidgets('fehlendes oder kaputtes ZIP: das Textfeld bleibt', (
    tester,
  ) async {
    for (final assets in [
      const InMemoryAssetSource(),
      InMemoryAssetSource(const {}, {
        'lib/tools/symbol_tables/zamonian/assets/zamonian.zip':
            Uint8List.fromList([1, 2, 3]),
      }),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, 'zamonian', assets: assets);
      expect(find.byKey(const ValueKey('symbols.view')), findsNothing);
      expect(find.byKey(const ValueKey('field:input')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
