// Hauptkategorien (ui:APP-79, APP-81, APP-83).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

ToolDefinition _tool(String id, {List<String> groups = const []}) =>
    ToolDefinition(
      id: id,
      titleKey: 'tool.$id',
      category: 'crypto',
      body: const FormBody([]),
      groups: groups,
    );

void main() {
  test('jedes Tool gehört zu genau einer Hauptkategorie', () {
    for (final tool in toolDefinitions) {
      final matches = MainCategory.values.where(
        (c) => c.folders.contains(tool.category),
      );
      expect(matches, hasLength(1), reason: '${tool.id}: ${tool.category}');
    }
  });

  test('IDs sind Adressteile und lösen sich auf', () {
    expect(MainCategory.symbolTables.id, 'symbol_tables');
    for (final category in MainCategory.values) {
      expect(MainCategory.byId(category.id), category);
    }
    expect(MainCategory.byId('x'), isNull);
  });

  test('leere Kategorien entfallen, die Reihenfolge ist fest', () {
    final all = toolsByCategory(toolDefinitions.reversed.toList());
    expect(all.values.every((tools) => tools.isNotEmpty), isTrue);
    expect(
      all.keys.map((c) => c.index),
      orderedEquals([...all.keys.map((c) => c.index)]..sort()),
    );
    expect(
      all.values.fold(0, (sum, tools) => sum + tools.length),
      toolDefinitions.length,
    );
  });

  test('Gruppe mit einem Tool wird übersprungen', () {
    final (:groups, :tools) = directMembers([
      _tool('a', groups: ['group.two']),
      _tool('b', groups: ['group.two', 'group.one']),
      _tool('c', groups: ['group.single']),
      _tool('d'),
    ]);
    expect(groups.keys, ['group.two']);
    expect(tools.map((t) => t.id), ['c', 'd']);
  });
}
