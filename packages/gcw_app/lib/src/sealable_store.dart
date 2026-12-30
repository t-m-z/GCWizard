/// Ein Speicher, der sich verschließen lässt.
///
/// Beim Laden einer Sicherung und beim Löschen aller Daten baut die App sich
/// neu auf (ui:ST-224). Seiten, die dabei verschwinden, speichern noch ihren
/// Stand; nach [seal] kommt davon nichts mehr an.
library;

import 'package:gcw_core/gcw_core.dart';

final class SealableStore implements KeyValueStore {
  SealableStore(this.inner);

  final KeyValueStore inner;
  bool _sealed = false;

  /// Ab jetzt wird nur noch gelesen.
  void seal() => _sealed = true;

  Future<void> _write(Future<void> Function() action) async {
    if (!_sealed) await action();
  }

  @override
  Future<String?> readString(String key) => inner.readString(key);

  @override
  Future<List<String>?> readStringList(String key) => inner.readStringList(key);

  @override
  Future<Set<String>> keys() => inner.keys();

  @override
  Future<void> writeString(String key, String value) =>
      _write(() => inner.writeString(key, value));

  @override
  Future<void> writeStringList(String key, List<String> value) =>
      _write(() => inner.writeStringList(key, value));

  @override
  Future<void> remove(String key) => _write(() => inner.remove(key));
}
