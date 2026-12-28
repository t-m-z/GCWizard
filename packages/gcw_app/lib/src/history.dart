/// Verlauf: Zustände speichern und wieder aufrufen (STATE-006/008/010/015).
///
/// Ablage über den Kern-Port `KeyValueStore`:
/// - `v1/history/index`: Liste der IDs, neueste zuerst,
/// - `v1/history/<id>`: ein Datensatz `{"v": 1, "data": {...}}` je Eintrag.
///
/// Warum ein Schlüssel je Eintrag statt einer großen JSON-Datei? Ein neuer
/// Eintrag schreibt nur einen kleinen Datensatz und den Index (U2: „kein
/// gigantisches JSON“). Der Umschlag `v` erlaubt spätere Migrationen.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

final class HistoryEntry {
  final String id;
  final String toolId;
  final DateTime at;
  final String summary;
  final Map<String, Object?> values;

  const HistoryEntry({
    required this.id,
    required this.toolId,
    required this.at,
    required this.summary,
    required this.values,
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'toolId': toolId,
    'at': at.toIso8601String(),
    'summary': summary,
    'values': values,
  };

  /// `null` bei unvollständigen Daten: Ein kaputter Datensatz wird
  /// übersprungen, nie mit erfundenen Werten gefüllt (ERR-004).
  static HistoryEntry? fromJson(Map<String, Object?> json) {
    if (json
        case {
          'id': final String id,
          'toolId': final String toolId,
          'at': final String at,
          'summary': final String summary,
          'values': final Map<String, Object?> values,
        }
        when id.isNotEmpty && DateTime.tryParse(at) != null) {
      return HistoryEntry(
        id: id,
        toolId: toolId,
        at: DateTime.parse(at),
        summary: summary,
        values: values,
      );
    }
    return null;
  }
}

final class HistoryStore {
  HistoryStore(this._store);

  final KeyValueStore _store;

  /// Index (IDs, neueste zuerst) im Speicher: `add` liest ihn nur beim ersten
  /// Mal und lädt nie alle Sätze neu (STATE-047, ADR-0050).
  List<String>? _index;
  static const _indexKey = 'v1/history/index';
  static const _prefix = 'v1/history/';

  String _recordKey(String id) => '$_prefix$id';

  Future<List<HistoryEntry>> load() async {
    final ids = await _store.readStringList(_indexKey) ?? const [];
    _index = ids;
    final entries = <HistoryEntry>[];
    for (final id in ids) {
      final raw = await _store.readString(_recordKey(id));
      if (raw == null) continue;
      final Object? decoded;
      try {
        decoded = jsonDecode(raw);
      } on FormatException {
        continue; // kaputter Datensatz: überspringen
      }
      if (decoded case {'v': 1, 'data': final Map<String, Object?> data}) {
        final entry = HistoryEntry.fromJson(data);
        if (entry != null) entries.add(entry);
      }
    }
    return entries;
  }

  Future<void> add(HistoryEntry entry) async {
    final record = jsonEncode({'v': 1, 'data': entry.toJson()});
    await _store.writeString(_recordKey(entry.id), record);
    final previous = _index ??=
        await _store.readStringList(_indexKey) ?? const [];
    final ids = [entry.id, ...previous.where((id) => id != entry.id)];

    // Keine Mengen- oder Größengrenze (Maintainer-Entscheid): nichts wird gekürzt.
    await _store.writeStringList(_indexKey, ids);
    _index = ids;
  }

  /// Räumt nach [days] / [entries] auf (0 = Kriterium aus, siehe retentionDrops).
  /// Läuft beim App-Start und nach einer geänderten
  /// Einstellung, **nicht** in [add]. Liefert die Zahl entfernter Einträge.
  /// Kaputte Datensätze bleiben unberührt (sie stehen nur im Index).
  Future<int> cleanUp({
    required int days,
    required int entries,
    required DateTime now,
  }) async {
    final all = await load();
    final drops = retentionDrops(
      all,
      timeOf: (e) => e.at,
      days: days,
      entries: entries,
      now: now,
    );
    if (drops.isEmpty) return 0;
    final dropIds = {for (final e in drops) e.id};
    final index = await _store.readStringList(_indexKey) ?? const [];
    await _store.writeStringList(_indexKey, [
      for (final id in index)
        if (!dropIds.contains(id)) id,
    ]);
    for (final id in dropIds) {
      await _store.remove(_recordKey(id));
    }
    _index = null; // beim nächsten add neu lesen
    return drops.length;
  }

  Future<void> clear() async {
    _index = null;
    for (final key in await _store.keys()) {
      if (key.startsWith(_prefix)) await _store.remove(key);
    }
  }
}
