// Tasten unter Textfeldern in der Oberfläche.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

Finder _key(String name) => find.byKey(ValueKey('keypad.$name'));

void main() {
  TextEditingController input(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('field:input')),
          matching: find.byType(EditableText),
        ),
      )
      .controller;

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.tap(_key(name));
    await tester.pumpAndSettle();
  }

  testWidgets('Morse tippen, löschen, am Cursor einfügen', (tester) async {
    await pumpTool(tester, 'morse', values: {'mode': 'decode'});
    for (final key in ['.', '-', ' ', '-', '.', '.']) {
      await tap(tester, key);
    }
    expect(input(tester).text, '.- -..');
    expect(find.text('AD'), findsOneWidget);
    await tap(tester, 'delete');
    expect(input(tester).text, '.- -.');

    input(tester).selection = const TextSelection.collapsed(offset: 2);
    await tap(tester, '.');
    expect(input(tester).text, '.-. -.');
    expect(input(tester).selection.baseOffset, 3);
    await tap(tester, 'delete');
    expect(input(tester).text, '.- -.');
    input(tester).selection = const TextSelection(
      baseOffset: 0,
      extentOffset: 3,
    );
    await tap(tester, 'delete');
    expect(input(tester).text, '-.');
    await tap(tester, 'delete');
    expect(input(tester).text, '-.', reason: 'Der Cursor steht am Anfang.');
  });

  testWidgets('Die Tasten folgen Richtung und Auswahl', (tester) async {
    await pumpTool(tester, 'morse', values: {'mode': 'encode'});
    expect(_key('.'), findsNothing);
    await tester.tap(find.text('Decode').last);
    await tester.pumpAndSettle();
    expect(_key('.'), findsOneWidget);
    expect(_key('―'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpTool(tester, 'tomtom', values: {'mode': 'decode'});
    await tester.enterText(find.byKey(const ValueKey('field:slash')), 'q');
    await tester.pumpAndSettle();
    await tap(tester, 'q');
    expect(input(tester).text, 'q');
  });

  testWidgets('Beghilos: Ziffern oder Buchstaben je nach Richtung', (
    tester,
  ) async {
    await pumpTool(tester, 'beghilos', values: {'mode': 'decode'});
    for (final key in ['7', '7', '1', '8']) {
      await tap(tester, key);
    }
    expect(input(tester).text, '7718');
    expect(find.text('BILL'), findsOneWidget);
    await tester.tap(find.text('Encode').last);
    await tester.pumpAndSettle();
    expect(_key('7'), findsNothing);
    expect(_key('g'), findsOneWidget);
  });

  testWidgets('Große Schrift bricht um, nichts läuft über', (tester) async {
    await pumpTool(
      tester,
      'morse',
      values: {'mode': 'decode', 'code': 'vail1844'},
      size: const Size(320, 1600),
      textScale: 3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_key('.')).width, greaterThanOrEqualTo(48));
  });
}
