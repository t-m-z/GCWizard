// Zeichen in Formeln ersetzen: Knöpfe am Feld und Dialog des Formelrechners.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

Finder _rewrite(String label) => find.byKey(ValueKey('rewrite.$label'));

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Variable Koordinate: Knöpfe unter dem Feld', (tester) async {
    await pumpTool(
      tester,
      'coords_variablecoordinate',
      values: {
        'coordinate': 'N 52° 12.(A x 100) E 13° 24.(max(A, 2))00',
        'variables': 'A = 1',
      },
    );
    final input = tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('field:coordinate')),
            matching: find.byType(EditableText),
          ),
        )
        .controller;
    bool enabled(String label) =>
        tester.widget<ActionChip>(_rewrite(label)).onPressed != null;

    expect(enabled('{ } → [ ]'), isFalse, reason: 'Nichts zu ersetzen.');
    await tap(tester, _rewrite('( ) → [ ]'));
    await tap(tester, _rewrite('x → *'));
    expect(input.text, 'N 52° 12.[A * 100] E 13° 24.[max(A, 2)]00');
    expect(enabled('( ) → [ ]'), isFalse);
    expect(enabled('x → *'), isFalse);
  });

  testWidgets('Formelrechner: alle Formeln mit Vorschau', (tester) async {
    await pumpTool(
      tester,
      'formulasolver',
      services: inMemoryServices(),
      values: {
        'input': jsonEncode({
          'name': 'x',
          'formulas': [
            {'formula': '(2 x 3)'},
            {'formula': '{4 x 5}'},
          ],
          'values': <Object?>[],
        }),
      },
    );
    Future<void> open() async {
      await tap(
        tester,
        find.byKey(const ValueKey('formulasolver.menu.formulas')),
      );
      await tap(tester, find.text('Replace in all formulas'));
    }

    final done = find.byKey(const ValueKey('dialog.done'));
    await open();
    expect(tester.widget<FilledButton>(done).onPressed, isNull);
    await tap(tester, _rewrite('x → *'));
    await tap(tester, _rewrite('( ) → [ ]'));
    expect(find.text('1 · [2 * 3]'), findsOneWidget);
    expect(find.text('2 · {4 * 5}'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(find.text('(2 x 3)'), findsOneWidget);

    await open();
    for (final label in ['( ) → [ ]', '{ } → [ ]', 'x → *']) {
      await tap(tester, _rewrite(label));
    }
    await tap(tester, done);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('[2 * 3]'), findsOneWidget);
    expect(find.text('= 6'), findsOneWidget);
    expect(find.text('= 20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
