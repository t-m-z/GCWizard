// Ländercodes: Die Namen erscheinen übersetzt und nach dem Namen sortiert, auch
// im kopierten Text.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_table.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

void main() {
  testWidgets('Liste übersetzt und sortiert', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpTool(tester, 'countries');
    await tester.tap(find.text('Vehicle registration codes'));
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();

    final table = tester.widget<GcwTable>(find.byType(GcwTable));
    final names = [for (final row in table.rows) row.first];
    expect(names.first, 'Abkhazia');
    expect(names, everyElement(isNot(startsWith('common_country_'))));
    expect(names.indexOf('Åland Islands'), lessThan(names.indexOf('Albania')));

    await tester.tap(find.byKey(const ValueKey('gcw_copy')));
    await tester.pumpAndSettle();
    expect(copied, startsWith('Country\tCode\nAbkhazia\tABH\n'));
  });

  testWidgets('360 dp und Textskala 2.0: kein Überlauf', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpTool(tester, 'countries', values: {'member': 'isocode'});
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.byType(GcwTable), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
