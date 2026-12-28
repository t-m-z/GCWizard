// ADR-0050: shared_preferences hinter KeyValueStore, Schreibfehler, Migration,
// add ohne Voll-Reload (STATE-040, 045, 046, 047).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/prefs_key_value_store.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Zählt Zugriffe, um „kein Voll-Reload“ zu belegen.
final class _CountingStore implements KeyValueStore {
  final _inner = InMemoryKeyValueStore();
  int reads = 0;
  int writes = 0;
  final List<String> readKeys = [];

  void reset() {
    reads = 0;
    writes = 0;
    readKeys.clear();
  }

  @override
  Future<String?> readString(String key) {
    reads++;
    readKeys.add(key);
    return _inner.readString(key);
  }

  @override
  Future<void> remove(String key) => _inner.remove(key);

  @override
  Future<Set<String>> keys() => _inner.keys();

  @override
  Future<List<String>?> readStringList(String key) {
    reads++;
    readKeys.add(key);
    return _inner.readStringList(key);
  }

  @override
  Future<void> writeString(String key, String value) {
    writes++;
    return _inner.writeString(key, value);
  }

  @override
  Future<void> writeStringList(String key, List<String> value) {
    writes++;
    return _inner.writeStringList(key, value);
  }
}

/// Plugin-Fake, dessen Schreibzugriffe scheitern (Quota, Platte voll).
final class _ThrowingPrefs implements SharedPreferencesWithCache {
  @override
  Future<void> setString(String key, String value) async =>
      throw StateError('QuotaExceededError');

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      throw StateError('QuotaExceededError');

  @override
  Future<void> remove(String key) async => throw StateError('disk full');

  @override
  String? getString(String key) => 'gelesen';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

HistoryEntry _entry(int i) => HistoryEntry(
  id: 'e$i',
  toolId: 'rotation_rot13',
  at: DateTime(2026, 1, 1).add(Duration(minutes: i)),
  summary: 's$i',
  values: {'input': 'x$i'},
);

void _useMock(Map<String, Object> legacy) {
  SharedPreferences.setMockInitialValues(legacy);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}

void main() {
  group('Schreibfehler (STATE-040)', () {
    final store = PrefsKeyValueStore(open: () async => _ThrowingPrefs());

    Future<void> expectStorageError(Future<void> Function() action) async {
      await expectLater(
        action(),
        throwsA(
          isA<AppException>()
              .having((e) => e.code, 'code', 'error_storage_write')
              .having((e) => e.kind, 'kind', ErrorKind.io),
        ),
      );
    }

    test(
      'writeString/writeStringList/remove melden error_storage_write',
      () async {
        await expectStorageError(() => store.writeString('v1/a', 'x'));
        await expectStorageError(() => store.writeStringList('v1/l', ['x']));
        await expectStorageError(() => store.remove('v1/a'));
      },
    );

    test('Lesen bleibt möglich, der Fehler wird nicht verschluckt', () async {
      expect(await store.readString('v1/a'), 'gelesen');
    });

    test('HistoryStore.add reicht den typisierten Fehler durch', () async {
      await expectStorageError(() => HistoryStore(store).add(_entry(1)));
    });
  });

  group('Adapter über der echten API (Mock-Plattform)', () {
    test('schreiben, lesen, Präfix, keys, remove', () async {
      _useMock({});
      final store = PrefsKeyValueStore(prefix: 'gold/');
      await store.writeString('v1/a', 'x');
      await store.writeStringList('v1/l', ['p', 'q']);
      expect(await store.readString('v1/a'), 'x');
      expect(await store.readStringList('v1/l'), ['p', 'q']);
      expect(await store.keys(), containsAll(['v1/a', 'v1/l']));
      await store.remove('v1/a');
      expect(await store.readString('v1/a'), isNull);
    });
  });

  group('Migration der alten API (STATE-046, Q-32)', () {
    test(
      'Schlüssel der alten API stehen danach ohne Präfix im Store',
      () async {
        _useMock({
          'v1/a': 'x',
          'v1/l': ['p', 'q'],
        });
        final store = PrefsKeyValueStore(); // öffnet und migriert
        expect(await store.readString('v1/a'), 'x');
        expect(await store.readStringList('v1/l'), ['p', 'q']);
      },
    );

    test('Standard: nur kopieren und prüfen, nichts löschen', () async {
      _useMock({
        'v1/a': 'x',
        'v1/l': ['p', 'q'],
      });
      final report = await migrateLegacyPrefs();
      expect(report.legacyKeys, {'v1/a', 'v1/l'});
      expect(report.missing, isEmpty);
      expect(report.removed, isFalse);
      final legacy = await SharedPreferences.getInstance();
      expect(legacy.getString('v1/a'), 'x'); // alter Schlüssel bleibt
    });

    test('Löschen nur auf Wunsch und nur, wenn alles angekommen ist', () async {
      _useMock({'v1/a': 'x'});
      final report = await migrateLegacyPrefs(removeLegacy: true);
      expect(report.removed, isTrue);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      expect(await SharedPreferencesAsync().getString('v1/a'), 'x');
    });

    test('fehlt ein Wert im neuen Speicher, bleibt alles stehen', () async {
      _useMock({'v1/a': 'x'});
      await migrateLegacyPrefs(); // Paketmigration ist damit abgeschlossen
      final legacy = await SharedPreferences.getInstance();
      await legacy.setString('v1/neu', 'y'); // wird nicht mehr kopiert
      final report = await migrateLegacyPrefs(removeLegacy: true);
      expect(report.missing, {'v1/neu'});
      expect(report.removed, isFalse);
      expect(legacy.getString('v1/a'), 'x');
      expect(legacy.getString('v1/neu'), 'y');
    });

    test('zweiter Lauf überschreibt neue Daten nicht (idempotent)', () async {
      _useMock({'v1/a': 'alt'});
      await migrateLegacyPrefs();
      await SharedPreferencesAsync().setString('v1/a', 'neu');
      await migrateLegacyPrefs();
      expect(await SharedPreferencesAsync().getString('v1/a'), 'neu');
    });
  });

  group('add ohne Voll-Reload (STATE-047)', () {
    test(
      'HistoryStore.add: nur Satz + Index schreiben, keine Sätze lesen',
      () async {
        final storage = _CountingStore();
        final store = HistoryStore(storage);
        for (var i = 0; i < 300; i++) {
          await store.add(_entry(i));
        }
        storage.reset();
        await store.add(_entry(1000));
        expect(storage.writes, 2); // Satz + Index
        expect(storage.reads, 0); // Index kommt aus dem Speicher
        expect((await store.load()).first.id, 'e1000');
      },
    );

    test('erstes add liest nur den Index', () async {
      final storage = _CountingStore();
      await storage.writeStringList('v1/history/index', ['e1']);
      await storage.writeString(
        'v1/history/e1',
        jsonEncode({'v': 1, 'data': _entry(1).toJson()}),
      );
      storage.reset();
      await HistoryStore(storage).add(_entry(2));
      expect(storage.readKeys, ['v1/history/index']);
      expect(await storage.readStringList('v1/history/index'), ['e2', 'e1']);
    });

    test('cleanUp und clear halten den Index-Cache gültig', () async {
      final store = HistoryStore(InMemoryKeyValueStore());
      await store.add(_entry(1));
      await store.add(_entry(2));
      await store.cleanUp(days: 0, entries: 1, now: DateTime(2026, 3, 1));
      await store.add(_entry(3));
      expect((await store.load()).map((e) => e.id), ['e3', 'e2']);
      await store.clear();
      await store.add(_entry(4));
      expect((await store.load()).map((e) => e.id), ['e4']);
    });

    test('Zwischenablage: add parst die Ablage nicht erneut', () async {
      final storage = _CountingStore();
      var n = 0;
      final service = ClipboardService(
        storage,
        now: () => DateTime.utc(2026),
        newId: () => 'c${n++}',
      );
      await service.add('a');
      storage.reset();
      final entries = await service.add('b');
      expect(storage.reads, 0);
      expect(storage.writes, 1);
      expect(entries.map((e) => e.text), ['b', 'a']);
      await service.clear();
      expect((await service.add('c')).map((e) => e.text), ['c']);
    });
  });
}
