// Unix- und Excel-Zeit in der App: Datumsfeld und Felder je Richtung.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gcw_app/src/tool_form.dart';

import 'support/pump.dart';

void main() {
  final definition = toolDefinitions.firstWhere((t) => t.id == 'epoch_time');
  Finder field(String id) => find.byKey(ValueKey('field:$id'));

  testWidgets('Datum eingeben, falscher Tag, andere Richtung', (tester) async {
    await pumpTool(tester, 'epoch_time', values: {'member': 'unix_time'});
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('946684800'), findsOneWidget);
    expect(field('timestamp'), findsNothing);

    await enter(tester, 'date.day', '31');
    await enter(tester, 'date.month', '2');
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('This date or time does not exist.'), findsWidgets);

    await enter(tester, 'date.day', '29');
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('951782400'), findsOneWidget);

    await tester.tap(find.text('Decode'));
    await tester.pumpAndSettle();
    expect(field('date'), findsNothing);
    expect(find.text('951782400'), findsNothing);
    await enter(tester, 'timestamp', '1687033472');
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('2023-06-17 20:24:32'), findsOneWidget);
  });

  testWidgets('Nur ein Datum: drei Teilfelder, keine Uhrzeit', (tester) async {
    await pumpTool(tester, 'dates_weekday', values: {'date': '2026-12-29'});
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Tuesday'), findsOneWidget);
    expect(field('date.day'), findsOneWidget);
    expect(field('date.hour'), findsNothing);

    await enter(tester, 'date.day', '30');
    await tester.pump(liveDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Wednesday'), findsOneWidget);
  });

  test('Formular: Datum aus Teilfeldern, Unlesbares bleibt sichtbar', () {
    final form = ToolForm(
      definition,
      initial: const {'member': 'unix_time', 'date': '-0044-03-15T01:02:03'},
    );
    addTearDown(form.dispose);
    expect(form.textController('date.year').text, '-44');
    expect(form.values()['date'], '-0044-03-15T01:02:03');
    expect(form.values().containsKey('timestamp'), isFalse);
    form.setMode('decode');
    expect(form.hasInput, isFalse);
    expect(form.values().containsKey('date'), isFalse);

    // Halb getippt oder unmöglich: Nach einem Neustart steht dasselbe da.
    for (final date in ['2023-02-31T10:00:00', '2023--T10::05']) {
      final restored = ToolForm(definition, initial: {'date': date});
      addTearDown(restored.dispose);
      expect(restored.values()['date'], date);
      expect(restored.textController('date.year').text, '2023');
    }

    final broken = ToolForm(definition, initial: const {'date': 'morgen'});
    addTearDown(broken.dispose);
    expect(broken.textController('date.year').text, 'morgen');
  });
}
