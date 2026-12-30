// Felder, die zur Auswahl nicht passen (`FieldSpec.when`), sind nicht zu sehen,
// behalten aber ihren Wert.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

Finder _field(String id) => find.byKey(ValueKey('field:$id'));

void main() {
  testWidgets('Ballistik zeigt nur die nötigen Felder', (tester) async {
    await pumpTool(tester, 'ballistics', size: const Size(500, 2400));
    expect(_field('angle'), findsOneWidget);
    expect(_field('velocity'), findsOneWidget);
    for (final id in ['duration', 'distance', 'mass', 'density']) {
      expect(_field(id), findsNothing, reason: id);
    }
    await choose(tester, 'drag', 'According to Newton');
    expect(_field('mass'), findsOneWidget);
    expect(_field('density'), findsOneWidget);
  });

  testWidgets('Ein verstecktes Feld stört nicht und behält seinen Wert', (
    tester,
  ) async {
    await pumpTool(tester, 'complex_numbers');
    await enter(tester, 'real', '-');
    await choose(tester, 'direction', 'Cartesian (a + b·i)');
    await run(tester);
    expect(_field('real'), findsNothing);
    expect(find.text('2.5'), findsOneWidget);
    await choose(tester, 'direction', 'Polar coordinates (r, φ)');
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: _field('real'),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      '-',
    );
  });

  testWidgets('Eigenes Alphabet erscheint erst mit der Auswahl', (
    tester,
  ) async {
    await pumpTool(tester, 'kamasutra');
    expect(_field('custom_alphabet'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pumpTool(tester, 'kamasutra', values: {'alphabet': 'custom'});
    expect(_field('custom_alphabet'), findsOneWidget);
  });
}
