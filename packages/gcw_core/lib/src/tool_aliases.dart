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

  /// Das Mitglied, falls [tool] eine Familie ist und eines feststeht.
  String? get memberId => values[memberKey] as String?;

  /// Die ID, unter der die App dieses Ziel führt (siehe [stateIdOf]).
  String get id => stateIdOf(tool.id, values);
}

/// ID für Favoriten, Zähler und Verlauf: bei Familien `<familie>/<mitglied>`,
/// sobald ein Mitglied gewählt ist, sonst die Tool-ID (STATE-031).
String stateIdOf(String toolId, Map<String, Object?> values) =>
    switch (values[memberKey]) {
      final String member => '$toolId/$member',
      _ => toolId,
    };

/// Die Ziele zu [ids] (siehe [stateIdOf]) in deren Reihenfolge. Unbekannte
/// entfallen (STATE-034).
List<ToolTarget> targetsOf(
  Iterable<ToolDefinition> tools,
  Iterable<String> ids,
) {
  final byId = {for (final tool in tools) tool.id: tool};
  return [for (final id in ids) ?_target((toolId) => byId[toolId], id)];
}

ToolTarget? _target(ToolDefinition? Function(String id) find, String id) {
  final slash = id.indexOf('/');
  if (slash < 0)
    return switch (find(id)) {
      final tool? => ToolTarget(tool),
      null => null,
    };
  final tool = find(id.substring(0, slash));
  final member = id.substring(slash + 1);
  if (tool == null || !_members(tool).any((m) => m.id == member)) return null;
  return ToolTarget(tool, {memberKey: member});
}

/// Löst [id] auf oder liefert `null`. Reihenfolge: heutige ID (auch
/// `<familie>/<mitglied>`), eingetragener Alias, abgeleiteter Alias `<familie>_<mitglied>`. Groß- und Kleinschreibung
/// zählt wie in den alten Links nicht.
ToolTarget? resolveTool(Iterable<ToolDefinition> tools, String id) {
  final wanted = id.toLowerCase();
  final today = _target(
    (toolId) => tools.where((tool) => tool.id == toolId).firstOrNull,
    wanted,
  );
  if (today != null) return today;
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
