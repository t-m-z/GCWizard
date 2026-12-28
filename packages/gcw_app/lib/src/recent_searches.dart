/// „Zuletzt gesucht“ (ui:APP-67): höchstens fünf Begriffe, neuester zuerst.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';

final class RecentSearches {
  RecentSearches(this._store);

  final KeyValueStore _store;
  static const _key = 'v1/usage.searches';
  static const maxItems = 5;

  Future<List<String>> load() async {
    final raw = await _store.readString(_key);
    if (raw == null) return const [];
    try {
      if (jsonDecode(raw) case {
        'v': 1,
        'data': {'items': final List<Object?> items},
      }) {
        return items.whereType<String>().take(maxItems).toList();
      }
    } on FormatException {
      // kaputter Datensatz: leere Liste
    }
    return const [];
  }

  /// Merkt sich [query] (getrimmt, nicht leer). Groß- und Kleinschreibung
  /// macht keinen neuen Begriff (ui:ST-124).
  Future<List<String>> add(String query) async {
    final term = query.trim();
    final old = await load();
    if (term.isEmpty) return old;
    final items = [
      term,
      ...old.where((t) => t.toLowerCase() != term.toLowerCase()),
    ].take(maxItems).toList();
    await _store.writeString(
      _key,
      jsonEncode({
        'v': 1,
        'data': {'items': items},
      }),
    );
    return items;
  }

  Future<void> clear() => _store.remove(_key);
}
