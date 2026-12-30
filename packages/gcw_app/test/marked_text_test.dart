import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  /// Die hervorgehobenen Texte aller Ergebnisse, in Reihenfolge.
  List<(String, Color)> marked(WidgetTester tester) => [
    for (final text in tester.widgetList<SelectableText>(
      find.byType(SelectableText),
    ))
      if (text.textSpan case TextSpan(:final children?))
        for (final span in children.cast<TextSpan>())
          if (span.style?.backgroundColor case final color?)
            (span.text!, color),
  ];

  testWidgets('Regulärer Ausdruck hebt Treffer im Text hervor', (tester) async {
    await pumpTool(
      tester,
      'regex',
      values: {'input': 'wacht 88\nacht', 'pattern': 'acht|8'},
    );
    await tester.pumpAndSettle();
    final hits = marked(tester);
    expect(hits.map((hit) => hit.$1), ['acht', '8', '8', 'acht']);
    // Nachbarn haben verschiedene Töne.
    expect(hits[1].$2, isNot(hits[2].$2));
    expect(find.text('Matches in the text'), findsOneWidget);
    // Ergebnis und Tabelle, aber nicht die wiederholte Eingabe.
    expect(find.byKey(const ValueKey('gcw_copy')), findsNWidgets(2));
  });

  testWidgets('Langer Text ist eingeklappt', (tester) async {
    await pumpTool(
      tester,
      'regex',
      values: {
        'input': [for (var i = 0; i < 20; i++) 'x$i'].join('\n'),
        'pattern': 'x[0-9]\n|19',
      },
    );
    await tester.pumpAndSettle();
    expect(marked(tester).map((hit) => hit.$1.trim()), [
      for (var i = 0; i < 10; i++) 'x$i',
    ]);
  });
}
