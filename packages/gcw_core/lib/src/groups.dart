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

/// Textschlüssel der Beschreibung je Gruppe (ui:APP-82). Eine neue Gruppe
/// kommt hier dazu.
const groupDescriptionKeys = <String, String>{
  'group.astronomy': 'group.astronomy.description',
  'group.colors': 'group.colors.description',
  'group.combinatorics': 'group.combinatorics.description',
  'group.coordinates': 'group.coordinates.description',
  'group.cross_sums': 'group.cross_sums.description',
  'group.dates': 'group.dates.description',
  'group.dna': 'group.dna.description',
  'group.hashes': 'group.hashes.description',
  'group.ip_addresses': 'group.ip_addresses.description',
  'group.keyboards': 'group.keyboards.description',
  'group.language_games': 'group.language_games.description',
  'group.letter_codes': 'group.letter_codes.description',
  'group.numbers': 'group.numbers.description',
  'group.periodic_table': 'group.periodic_table.description',
  'group.primes': 'group.primes.description',
  'group.randomizer': 'group.randomizer.description',
  'group.resistors': 'group.resistors.description',
  'group.science': 'group.science.description',
  'group.triangles': 'group.triangles.description',
  'group.uic': 'group.uic.description',
  'group.weather': 'group.weather.description',
  'group.wherigo': 'group.wherigo.description',
};
