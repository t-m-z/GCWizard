/// Auswahlgruppen und Reihenfolge (TOOL-012, TOOL-035, T3).
///
/// Im Bestand ergibt sich die Reihenfolge mancher Unterlisten aus der Position
/// in `registry.dart`. Im Neubau ist sie **ausdrücklich**: Jede Definition nennt
/// ihre Gruppen (`groups`) und ihre Position (`order`). Diese Funktion baut
/// daraus die Gruppen – ohne Generator, ohne handgepflegte Liste.
library;

import 'tool.dart';

/// Gruppen-ID → Tools in fester Reihenfolge: erst `order`, dann `id`.
///
/// Gleiche `order`-Werte werden nach `id` sortiert, damit das Ergebnis nie
/// vom Dateisystem oder von der Reihenfolge des Generators abhängt.
Map<String, List<ToolDefinition>> toolGroups(List<ToolDefinition> tools) {
  final groups = <String, List<ToolDefinition>>{};
  for (final tool in tools) {
    for (final group in tool.groups) {
      (groups[group] ??= []).add(tool);
    }
  }
  for (final list in groups.values) {
    list.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
    });
  }
  // Auch die Gruppen selbst stabil sortieren (nach ID).
  return {for (final key in groups.keys.toList()..sort()) key: groups[key]!};
}
