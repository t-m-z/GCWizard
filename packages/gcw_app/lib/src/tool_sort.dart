/// Sortierung der Werkzeuglisten und Favoriten (ui:APP-90, ui:ST-87).
library;

import 'package:gcw_core/gcw_core.dart';

import 'l10n.dart';

enum ToolSort {
  alphabetical('sort_alphabetical'),
  frequent('sort_frequent'),
  recent('sort_recent');

  const ToolSort(this.labelKey);

  final String labelKey;

  static const _key = 'v1/settings/toollist.sort';

  /// Gewählte Voreinstellung. Fehlt sie oder ist sie unbekannt, gilt A–Z.
  static Future<ToolSort> load(KeyValueStore store) async =>
      ToolSort.values.asNameMap()[await store.readString(_key)] ??
      ToolSort.alphabetical;

  Future<void> save(KeyValueStore store) => store.writeString(_key, name);
}

/// Ordnet [targets]; bei Gleichstand nach Titel, nie Benutztes ans Ende.
List<ToolTarget> sortTargets(
  String locale,
  Iterable<ToolTarget> targets,
  ToolSort sort, {
  Map<String, int> usageCounts = const {},
  Map<String, DateTime> lastUsed = const {},
}) {
  final tools = targetsByTitle(locale, targets);
  int rank(ToolTarget target) => switch (sort) {
    ToolSort.alphabetical => 0,
    ToolSort.frequent => usageCounts[target.id] ?? 0,
    ToolSort.recent => lastUsed[target.id]?.millisecondsSinceEpoch ?? 0,
  };
  // `sort` ist nicht stabil; bei gleichem Rang entscheidet der Titel.
  final ranked = [
    for (final (place, tool) in tools.indexed) (rank(tool), place, tool),
  ]..sort((a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2 - b.$2);
  return [for (final (_, _, tool) in ranked) tool];
}
