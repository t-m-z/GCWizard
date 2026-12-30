// Tauschknopf neben Feldern und Hinweis unter dem Ergebnis.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

String _text(WidgetTester tester, String id) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(ValueKey('field:$id')),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

IconButton _button(WidgetTester tester, String id) =>
    tester.widget(find.byKey(ValueKey('swap:$id')));

void main() {
  testWidgets('Polybios tauscht Zeilen und Spalten', (tester) async {
    await pumpTool(tester, 'polybios');
    // Leere Spalten heißen „wie die Zeilen“: nichts zu tauschen.
    expect(_button(tester, 'rows').onPressed, isNull);
    await enter(tester, 'columns', 'ABCDE');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('swap:rows')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('swap:rows')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'rows'), 'ABCDE');
    expect(_text(tester, 'columns'), '12345');
  });

  testWidgets('Der Einheiten-Umrechner tauscht die Einheiten', (tester) async {
    await pumpTool(tester, 'unit_converter');
    await run(tester);
    expect(find.textContaining('0.621371'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('swap:from')));
    await run(tester);
    expect(find.textContaining('1.609344'), findsWidgets);
  });

  testWidgets('Hinweis bei zu kurzem Schlüssel', (tester) async {
    const notice = 'The key is shorter than the text.';
    await pumpTool(tester, 'onetimepad');
    await enter(tester, 'input', 'HALLO');
    await enter(tester, 'key', 'ABC');
    await run(tester);
    expect(find.textContaining(notice), findsOneWidget);
    await enter(tester, 'key', 'ABCDE');
    await run(tester);
    expect(find.textContaining(notice), findsNothing);
  });
}
