// „Sortierung der Tools und Favoriten“ (ui:ST-87, ui:APP-86).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tool_sort.dart';
import 'package:gcw_app/src/tool_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/location.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

List<String> _shown(WidgetTester tester) => [
  for (final tile in tester.widgetList<ToolTile>(find.byType(ToolTile)))
    tile.tool.id,
];

void main() {
  testWidgets('Gilt für Listen und Favoriten und bleibt gespeichert', (
    tester,
  ) async {
    final services = inMemoryServices();
    await services.usage.raise({'morse': 2, 'rotation/rot5': 5});
    await services.favorites.addAll({'abaddon', 'morse', 'rotation/rot5'});
    await pumpApp(tester, services: services);
    await visit(tester, '/favorites');
    expect(_shown(tester), ['abaddon', 'morse', 'rotation']);

    await visit(tester, '/settings');
    final often = find.descendant(
      of: find.byKey(const ValueKey('settings.tool_sort')),
      matching: find.text('Often'),
    );
    await tester.ensureVisible(often);
    await tester.pumpAndSettle();
    await tester.tap(often);
    await tester.pumpAndSettle();
    expect(await ToolSort.load(services.storage), ToolSort.frequent);

    await visit(tester, '/favorites');
    expect(_shown(tester), ['rotation', 'morse', 'abaddon']);
    await visit(tester, '/tools');
    expect(find.text('All tools'), findsOneWidget);
    await visit(tester, '/tools/all');
    expect(_shown(tester).take(2), ['rotation', 'morse']);

    // Die Wahl in der Liste gilt nur dort (ui:APP-100).
    await tester.tap(find.text('A–Z'));
    await tester.pumpAndSettle();
    expect(_shown(tester).first, isNot('rotation'));
    expect(await ToolSort.load(services.storage), ToolSort.frequent);
  });

  testWidgets('Direkt geöffnete Liste folgt der Einstellung', (tester) async {
    final services = inMemoryServices();
    await services.usage.raise({'morse': 2});
    await ToolSort.frequent.save(services.storage);
    await pumpApp(tester, services: services);
    await visit(tester, '/tools/all');
    expect(_shown(tester).first, 'morse');
  });
}
