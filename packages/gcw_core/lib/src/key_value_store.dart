/// Speicher-Port des Kerns (STATE-006/008, ARCH-005).
///
/// Der Kern und die Stores kennen nur diese Schnittstelle; die App entscheidet,
/// ob SharedPreferences, localStorage oder ein Test-Fake dahinter liegt.
library;

abstract interface class KeyValueStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<List<String>?> readStringList(String key);
  Future<void> writeStringList(String key, List<String> value);
  Future<void> remove(String key);

  /// Alle Schlüssel (für Pruning/Migration).
  Future<Set<String>> keys();
}

/// Test- und Vorschau-Implementierung ohne Plattform.
final class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> _values = {};

  @override
  Future<String?> readString(String key) async => _values[key] as String?;

  @override
  Future<void> writeString(String key, String value) async =>
      _values[key] = value;

  @override
  Future<List<String>?> readStringList(String key) async =>
      (_values[key] as List<String>?)?.toList();

  @override
  Future<void> writeStringList(String key, List<String> value) async =>
      _values[key] = List<String>.from(value);

  @override
  Future<void> remove(String key) async => _values.remove(key);

  @override
  Future<Set<String>> keys() async => _values.keys.toSet();
}
