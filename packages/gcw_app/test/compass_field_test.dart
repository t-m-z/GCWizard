// Kompassrose neben Peilungen.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  testWidgets('Himmelsrichtung wählen schreibt die Grad ins Feld', (
    tester,
  ) async {
    await pumpTool(tester, 'coords_orthogonalprojection_bearing');
    final button = find.byTooltip('Choose direction');
    expect(button, findsOneWidget);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('North-Northeast'));
    await tester.pumpAndSettle();
    expect(find.text('22.5'), findsOneWidget);
    expect(find.text('North-Northeast (NNE)'), findsOneWidget);
  });

  testWidgets('Getippte Grad nennen die Richtung', (tester) async {
    await pumpTool(tester, 'coords_orthogonalprojection_bearing');
    await enter(tester, 'bearing', '11,25');
    await tester.pumpAndSettle();
    expect(find.text('North by East (NbE)'), findsOneWidget);
    await enter(tester, 'bearing', '12');
    await tester.pumpAndSettle();
    expect(find.text('North by East (NbE)'), findsNothing);
    expect(find.byKey(const ValueKey('field:bearing')), findsOneWidget);
  });
}
