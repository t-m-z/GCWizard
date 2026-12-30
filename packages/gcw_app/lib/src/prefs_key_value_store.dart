/// `shared_preferences` als Adapter für den Kern-Port `KeyValueStore`
/// (ADR-0050, STATE-045).
///
/// Nur diese Datei kennt das Plugin/die Plattform. Stores und Widgets arbeiten
/// mit der Schnittstelle (ARCH-005/006). Der optionale Präfix trennt
/// Build-Kanäle im Web (BUILD-020).
///
/// Es wird `SharedPreferencesWithCache` benutzt (ohne `allowList`, die Schlüssel
/// `v1/tabs/<id>` sind dynamisch): Lesen kommt aus dem Cache im Speicher,
/// Schreiben geht an die Plattform. Beim ersten Öffnen läuft einmalig die
/// Paket-Migration von der alten API ([migrateLegacyPrefs], STATE-046).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/util/legacy_to_async_migration_util.dart';

/// Schlüssel, der in der neuen API den Abschluss der Paket-Migration markiert.
/// Darf nie geändert oder überschrieben werden (sonst läuft sie erneut).
const legacyMigrationKey = 'gcw.legacy_migration_done';

const _options = SharedPreferencesOptions();

Future<SharedPreferencesWithCache> _openDefault() async {
  await migrateLegacyPrefs();
  return SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
}

/// Ergebnis der Migration alter Schlüssel (Prüfbericht).
final class LegacyMigrationReport {
  const LegacyMigrationReport({
    required this.legacyKeys,
    required this.missing,
    required this.removed,
  });

  /// Schlüssel, die die alte API kannte.
  final Set<String> legacyKeys;

  /// Alte Schlüssel, deren Wert in der neuen API fehlt oder abweicht.
  final Set<String> missing;

  /// `true`, wenn die alten Schlüssel gelöscht wurden.
  final bool removed;
}

/// Überträgt die Schlüssel der alten `SharedPreferences`-API (Präfix
/// `flutter.`, Q-32) in die neue API und prüft das Ergebnis (STATE-046).
///
/// Die Paketfunktion kopiert nur und löscht nichts; sie ist idempotent
/// ([legacyMigrationKey]). **Standard: nur kopieren und prüfen.** Die alten
/// Schlüssel werden nur gelöscht, wenn [removeLegacy] gesetzt ist **und** jeder
/// alte Wert in der neuen API vorhanden und gleich ist (die App setzt das erst,
/// wenn auch die Schema-Migration fehlerfrei lief, STATE-017).
///
/// Nicht verifiziert (Q-32): wie `getKeys()` das Präfix je Plattform
/// zurückgibt. Der Test deckt nur die VM/den Mock ab; vor dem Einsatz mit
/// echten 3.x-Daten auf Android, iOS und Web prüfen.
Future<LegacyMigrationReport> migrateLegacyPrefs({
  bool removeLegacy = false,
}) async {
  final legacy = await SharedPreferences.getInstance();
  await migrateLegacySharedPreferencesToSharedPreferencesAsyncIfNecessary(
    legacySharedPreferencesInstance: legacy,
    sharedPreferencesAsyncOptions: _options,
    migrationCompletedKey: legacyMigrationKey,
  );
  final target = SharedPreferencesAsync(options: _options);
  final keys = {...legacy.getKeys()}..remove(legacyMigrationKey);
  final missing = <String>{};
  for (final key in keys) {
    final value = legacy.get(key);
    final copied = switch (value) {
      final String s => await target.getString(key) == s,
      final List<Object?> l => _sameList(await target.getStringList(key), l),
      _ => await target.containsKey(key),
    };
    if (!copied) missing.add(key);
  }
  final remove = removeLegacy && missing.isEmpty;
  if (remove) {
    for (final key in keys) {
      await legacy.remove(key);
    }
  }
  return LegacyMigrationReport(
    legacyKeys: keys,
    missing: missing,
    removed: remove,
  );
}

/// Werte der alten App zu [keys], so wie sie dort stehen (STATE-017).
Future<Map<String, Object?>> readLegacyPrefs(Iterable<String> keys) async {
  final legacy = await SharedPreferences.getInstance();
  return {
    for (final key in keys)
      if (legacy.containsKey(key)) key: legacy.get(key),
  };
}

/// Löscht [keys] der alten App und ihre Kopie aus der Paket-Migration.
Future<void> removeLegacyPrefs(Iterable<String> keys) async {
  final legacy = await SharedPreferences.getInstance();
  final copies = SharedPreferencesAsync(options: _options);
  for (final key in keys) {
    await legacy.remove(key);
    await copies.remove(key);
  }
}

bool _sameList(List<String>? a, List<Object?> b) =>
    a != null &&
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

final class PrefsKeyValueStore implements KeyValueStore {
  /// [open] ersetzt das Öffnen des Plugins (Tests mit einem Fake, der wirft).
  PrefsKeyValueStore({
    this.prefix = '',
    Future<SharedPreferencesWithCache> Function()? open,
  }) : _open = open ?? _openDefault;

  /// z. B. `gold/`; leer für die Normal-Variante.
  final String prefix;
  final Future<SharedPreferencesWithCache> Function() _open;

  Future<SharedPreferencesWithCache>? _prefs;

  Future<SharedPreferencesWithCache> get _instance => _prefs ??= _open();

  String _key(String key) => '$prefix$key';

  /// Schreibfehler (Browser-Quota, Platte voll) werden nicht verschluckt:
  /// Jeder Fehler des Plugins wird zum typisierten Fehler (Q1, ERR-002,
  /// STATE-040). Er läuft bis PlatformDispatcher.onError (main.dart) und
  /// zeigt den Dialog. Ein bereits typisierter Fehler bleibt unverändert.
  static Future<void> _write(Future<void> Function() action) async {
    try {
      await action();
    } on AppException {
      rethrow;
    } on Object {
      throw const AppException('error_storage_write', kind: ErrorKind.io);
    }
  }

  @override
  Future<String?> readString(String key) async =>
      (await _instance).getString(_key(key));

  @override
  Future<void> writeString(String key, String value) =>
      _write(() async => (await _instance).setString(_key(key), value));

  @override
  Future<List<String>?> readStringList(String key) async =>
      (await _instance).getStringList(_key(key));

  @override
  Future<void> writeStringList(String key, List<String> value) =>
      _write(() async => (await _instance).setStringList(_key(key), value));

  @override
  Future<void> remove(String key) =>
      _write(() async => (await _instance).remove(_key(key)));

  @override
  Future<Set<String>> keys() async {
    final all = (await _instance).keys;
    if (prefix.isEmpty) return all;
    // Stores arbeiten mit unpräfixierten Schlüsseln (history., v1/...).
    return {
      for (final key in all)
        if (key.startsWith(prefix)) key.substring(prefix.length),
    };
  }
}
