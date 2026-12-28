/// Alte IDs auf heutige Tools abbilden (TOOL-003, TOOL-034, NAV-005).
///
/// Eine einmal veröffentlichte ID bleibt gültig: Links, Tabs, Verlauf und
/// Favoriten zeigen darauf. Wird ein Tool umbenannt oder Teil einer Familie,
/// nennt seine Definition die alte ID in `aliases`. Hier steht die Auflösung,
/// rein und ohne UI, damit App und spätere Datenmigration dieselbe nutzen.
library;

import 'fields.dart';
import 'tool.dart';

/// Ziel einer aufgelösten ID: das Tool und die Werte, die der Alias festlegt.
final class ToolTarget {
  final ToolDefinition tool;
  final Map<String, Object?> values;
  const ToolTarget(this.tool, [this.values = const {}]);
}

/// Löst [id] auf oder liefert `null`. Reihenfolge: heutige ID, eingetragener
/// Alias, abgeleiteter Alias `<familie>_<mitglied>`. Groß- und Kleinschreibung
/// zählt wie in den alten Links nicht.
ToolTarget? resolveTool(Iterable<ToolDefinition> tools, String id) {
  final wanted = id.toLowerCase();
  for (final tool in tools) {
    if (tool.id == wanted) return ToolTarget(tool);
  }
  for (final tool in tools) {
    for (final alias in tool.aliases) {
      if (alias.id.toLowerCase() == wanted) {
        return ToolTarget(tool, alias.values);
      }
    }
  }
  for (final tool in tools) {
    for (final member in _members(tool)) {
      if (_memberAlias(tool, member) == wanted) {
        return ToolTarget(tool, {memberKey: member.id});
      }
    }
  }
  return null;
}

/// Prüft alle Aliase: eindeutig, keine heutige ID, nur gültige Werte. Leere
/// Liste = in Ordnung.
List<String> aliasProblems(Iterable<ToolDefinition> tools) {
  final problems = <String>[];
  final owners = <String, String>{for (final t in tools) t.id: t.id};
  void claim(String alias, String tool) {
    final owner = owners[alias.toLowerCase()];
    if (owner != null) {
      problems.add('$tool: `$alias` gehört schon zu `$owner`');
    }
    owners[alias.toLowerCase()] = tool;
  }

  for (final tool in tools) {
    for (final member in _members(tool)) {
      claim(_memberAlias(tool, member), tool.id);
    }
    for (final alias in tool.aliases) {
      claim(alias.id, tool.id);
      for (final key in alias.values.keys) {
        if (!tool.acceptedKeys.contains(key)) {
          problems.add('${tool.id}: `${alias.id}` setzt unbekanntes `$key`');
        }
      }
      final member = alias.values[memberKey];
      if (member != null && !_members(tool).any((m) => m.id == member)) {
        problems.add('${tool.id}: `${alias.id}` nennt Mitglied `$member`');
      }
    }
  }
  return problems;
}

List<Choice> _members(ToolDefinition tool) => switch (tool.body) {
  FamilyBody(:final members) => members,
  _ => const [],
};

String _memberAlias(ToolDefinition tool, Choice member) =>
    '${tool.id}_${member.id}';
