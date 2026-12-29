// Zufallsgeneratoren in der App: Der Knopf trägt eine neue Startzahl ein.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  testWidgets('erst „Neu würfeln“ liefert ein Ergebnis', (tester) async {
    var seed = 41;
    await pumpApp(tester, services: inMemoryServices(newSeed: () => ++seed));
    await visit(tester, '/tool/randomizer_dice');
    expect(find.text('Result'), findsNothing);

    final field = find.descendant(
      of: find.byKey(const ValueKey('field:seed')),
      matching: find.byType(EditableText),
    );
    final button = find.byKey(const ValueKey('seed.new'));
    for (final expected in ['42', '43']) {
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(tester.widget<EditableText>(field).controller.text, expected);
      expect(find.text('Result'), findsOneWidget);
    }

    // Feld geleert: kein Lauf, kein Fehler.
    await tester.enterText(field, '');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Result'), findsNothing);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('Passwort: eine lange Startzahl', (tester) async {
    await pumpApp(tester, services: inMemoryServices(newSeed: () => 10));
    await visit(tester, '/tool/randomizer_password');
    final button = find.byKey(const ValueKey('seed.new'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final field = find.descendant(
      of: find.byKey(const ValueKey('field:seed')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(field).controller.text, '0000000a' * 4);
    expect(find.text('Result'), findsOneWidget);
  });
}
