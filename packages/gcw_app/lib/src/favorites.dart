/// Favoriten (APP-1 Ziel „Favoriten“, STATE-008, ADR-0004).
///
/// Eine geordnete Liste von IDs unter `v1/favorites`: Tools und Mitglieder von
/// Familien (`<familie>/<mitglied>`, STATE-031). Neue Favoriten
/// kommen ans Ende; die Reihenfolge bleibt so, wie die Nutzerin sie anlegt.
///
/// `ChangeNotifier`: Stern im Tool, Favoritenseite und Seitenleiste lesen
/// dieselbe Quelle und bauen sich bei einer Änderung neu (eine Wahrheit).
library;

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

final class FavoritesStore extends ChangeNotifier {
  FavoritesStore(this._store);

  final KeyValueStore _store;
  static const _key = 'v1/favorites';
  List<String> _ids = const [];

  List<String> get ids => _ids;
  bool contains(String id) => _ids.contains(id);

  Future<void> load() async {
    _ids = await _store.readStringList(_key) ?? const [];
    notifyListeners();
  }

  Future<void> toggle(String id) async {
    _ids = contains(id) ? [..._ids.where((x) => x != id)] : [..._ids, id];
    notifyListeners();
    await _store.writeStringList(_key, _ids);
  }

  /// Hängt [ids] an, die noch fehlen. Liefert, wie viele neu sind.
  Future<int> addAll(Iterable<String> ids) async {
    final before = await _store.readStringList(_key) ?? const [];
    _ids = {...before, ...ids}.toList();
    notifyListeners();
    await _store.writeStringList(_key, _ids);
    return _ids.length - before.length;
  }
}
