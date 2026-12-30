// Knopf unter dem Ergebnis: von der Prüfziffer zur Wagennummer.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  testWidgets('UPC öffnet „Binärcode zu Bild“', (tester) async {
    final opened = <OpenToolAction>[];
    await pumpTool(
      tester,
      'universalproductcode',
      onOpenTool: (action) async => opened.add(action),
    );
    await enter(tester, 'input', '036000291452');
    await run(tester);
    final button = find.byKey(const ValueKey('open_tool.binary2image'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    expect(opened.single.toolId, 'binary2image');
    expect('${opened.single.values['input']}', contains('101000'));
  });
}
