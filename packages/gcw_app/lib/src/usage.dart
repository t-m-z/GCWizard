/// Nutzungszähler für die Sortierung „Häufig“ (STATE-023).
///
/// Ein Schlüssel je Tool: `v1/usage/<toolId>`, bei Familien je Mitglied
/// (`v1/usage/<familie>/<mitglied>`, STATE-031), mit `{"v": 1, "data":
/// {"count": n, "lastUsed": "<ISO-Zeit>"}}`. Der Zähler ist unabhängig vom
/// Verlauf (Verlauf löschen lässt ihn stehen).
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

final class UsageStore {
  UsageStore(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final KeyValueStore _store;
  final DateTime Function() _now;
  static const _prefix = 'v1/usage/';

  /// Tool-ID → Anzahl. Liest alle Zähler über `keys()`.
  Future<Map<String, int>> load() async {
    final counts = <String, int>{};
    for (final key in await _store.keys()) {
      if (!key.startsWith(_prefix)) continue;
      final count = _count(await _store.readString(key));
      if (count != null) counts[key.substring(_prefix.length)] = count;
    }
    return counts;
  }

  /// Tool-ID → Zeitpunkt der letzten Benutzung (Sortierung „Zuletzt“, APP-90).
  Future<Map<String, DateTime>> lastUsed() async {
    final result = <String, DateTime>{};
    for (final key in await _store.keys()) {
      if (!key.startsWith(_prefix)) continue;
      final raw = await _store.readString(key);
      if (raw == null) continue;
      try {
        if (jsonDecode(raw) case {
          'v': 1,
          'data': {'lastUsed': final String at},
        }) {
          final time = DateTime.tryParse(at);
          if (time != null) result[key.substring(_prefix.length)] = time;
        }
      } on FormatException {
        // kaputter Datensatz zählt nicht
      }
    }
    return result;
  }

  Future<Map<String, int>> increment(String toolId) async {
    final key = '$_prefix$toolId';
    final count = (_count(await _store.readString(key)) ?? 0) + 1;
    await _store.writeString(
      key,
      jsonEncode({
        'v': 1,
        'data': {'count': count, 'lastUsed': _now().toIso8601String()},
      }),
    );
    return load();
  }

  /// Übernimmt Zähler aus einer anderen Quelle; je Tool gilt der höhere. Wann
  /// das Tool zuletzt lief, ist nicht bekannt und fehlt deshalb.
  Future<void> raise(Map<String, int> counts) async {
    final known = await load();
    final times = await lastUsed();
    for (final MapEntry(key: id, value: count) in counts.entries) {
      if (count <= (known[id] ?? 0)) continue;
      await _store.writeString(
        '$_prefix$id',
        jsonEncode({
          'v': 1,
          'data': {'count': count, 'lastUsed': ?times[id]?.toIso8601String()},
        }),
      );
    }
  }

  Future<void> clear() async {
    for (final key in await _store.keys()) {
      if (key.startsWith(_prefix)) await _store.remove(key);
    }
  }

  int? _count(String? raw) {
    if (raw == null) return null;
    try {
      if (jsonDecode(raw) case {'v': 1, 'data': {'count': final int count}}) {
        return count;
      }
    } on FormatException {
      // kaputter Datensatz zählt nicht
    }
    return null;
  }
}
