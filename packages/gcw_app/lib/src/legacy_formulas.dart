/// Formelgruppen der alten App.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

import 'legacy_records.dart';
import 'tool_data.dart';

/// Die Form einer Formelgruppe ist gleich geblieben.
Future<int> importLegacyGroups(KeyValueStore storage, Object? value) async {
  final data = ToolDataStore(storage, 'formulasolver');
  final groups = [...legacyList(await data.read())];
  String content(Object? group) =>
      jsonEncode({...group! as Map<String, Object?>}..remove('id'));
  final known = {
    for (final group in groups)
      if (group is Map<String, Object?>) content(group),
  };
  final ids = {
    for (final group in groups)
      if (group case {'id': final int id}) id,
  };
  var added = 0;
  for (final group in legacyRecords(value)) {
    if (group['formulas'] is! List && group['values'] is! List) continue;
    if (!known.add(content(group))) continue;
    var id = 1;
    while (!ids.add(id)) {
      id++;
    }
    groups.add({...group, 'id': id});
    added++;
  }
  if (added > 0) await data.write(groups);
  return added;
}
