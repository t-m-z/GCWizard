/// Hauptkategorien der App in fester Reihenfolge (ui:APP-79).
///
/// `ToolDefinition.category` nennt den Ordner des Tools (`crypto`, `math` …).
/// Mehrere Ordner können zu einer Hauptkategorie gehören; die Zuordnung steht
/// nur hier. Ein Test verlangt, dass jeder Ordner genau einmal vorkommt.
library;

import 'groups.dart';
import 'tool.dart';

enum MainCategory {
  cryptography({'crypto'}),
  coordinates({'coords'}),
  symbolTables({'symbolTables', 'symbols'}),
  scienceAndTechnology({'science', 'math', 'numbers'}),
  imagesAndFiles({'images', 'files'}),
  games({'games'}),
  generalCodebreakers({'codebreakers'}),
  miscellaneous({'jobs', 'misc'});

  const MainCategory(this.folders);

  /// Werte von `ToolDefinition.category`, die hierher gehören.
  final Set<String> folders;

  /// Textschlüssel des Namens.
  String get titleKey => 'category.$id';

  /// Name in der Adresse `/category/<id>`, zum Beispiel `symbol_tables`.
  String get id =>
      name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

  static MainCategory? of(ToolDefinition tool) {
    for (final category in values) {
      if (category.folders.contains(tool.category)) return category;
    }
    return null;
  }

  static MainCategory? byId(String id) {
    for (final category in values) {
      if (category.id == id) return category;
    }
    return null;
  }
}

/// Hauptkategorie → ihre Tools. Kategorien ohne Tool entfallen.
Map<MainCategory, List<ToolDefinition>> toolsByCategory(
  List<ToolDefinition> tools,
) {
  final result = {for (final c in MainCategory.values) c: <ToolDefinition>[]};
  for (final tool in tools) {
    result[MainCategory.of(tool)]?.add(tool);
  }
  return result..removeWhere((_, members) => members.isEmpty);
}

/// Direkte Mitglieder einer Kategorie: Gruppen und Tools ohne Gruppe
/// (ui:APP-81). Eine Gruppe mit genau einem Tool wird übersprungen, das Tool
/// steht dann selbst in der Liste (ui:APP-83).
({Map<String, List<ToolDefinition>> groups, List<ToolDefinition> tools})
directMembers(List<ToolDefinition> members) {
  final groups = toolGroups(members)
    ..removeWhere((_, tools) => tools.length < 2);
  return (
    groups: groups,
    tools: [
      for (final tool in members)
        if (!tool.groups.any(groups.containsKey)) tool,
    ],
  );
}
