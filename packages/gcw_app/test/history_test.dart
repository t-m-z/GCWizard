// Verlauf: keine Grenzen, Schlüssel, kaputte Datensätze (STATE-010, STATE-038).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/retention_settings.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/test_services.dart';

HistoryEntry _entry(int i) => HistoryEntry(
  id: 'e$i',
  toolId: 'rotation_rot13',
  at: DateTime(2026, 1, 1).add(Duration(minutes: i)),
  summary: 's$i',
  values: {'input': 'x$i'},
);

void main() {
  test(
    'Verlauf hat keine Mengengrenze, neueste zuerst, ohne Duplikate',
    () async {
      final storage = InMemoryKeyValueStore();
      final store = HistoryStore(storage);
      const count = 1500;
      // Schnell vorbefüllen (Datensätze direkt im Speicher, neueste zuerst),
      // die letzten Einträge laufen über `add`.
      for (var i = 0; i < count - 2; i++) {
        final record = jsonEncode({'v': 1, 'data': _entry(i).toJson()});
        await storage.writeString('v1/history/e$i', record);
      }
      await storage.writeStringList('v1/history/index', [
        for (var i = count - 3; i >= 0; i--) 'e$i',
      ]);
      await store.add(_entry(count - 2));
      await store.add(_entry(count - 1));
      await store.add(_entry(3)); // gleiche ID: rückt nach vorn, kein Duplikat
      final entries = await store.load();
      expect(entries, hasLength(count));
      expect(entries.first.id, 'e3');
      expect(entries[1].id, 'e${count - 1}');
      expect(entries.last.id, 'e0');
      expect(entries.map((e) => e.id).toSet(), hasLength(count));
      // Nichts wurde gelöscht.
      expect(await storage.readString('v1/history/e0'), isNotNull);
    },
  );

  test('sehr großer Datensatz wird vollständig gespeichert', () async {
    final storage = InMemoryKeyValueStore();
    final store = HistoryStore(storage);
    final big = 'x' * (600 * 1024);
    await store.add(_entry(1));
    await store.add(
      HistoryEntry(
        id: 'big',
        toolId: 'rotation_rot13',
        at: DateTime(2026, 2, 1),
        summary: 'groß',
        values: {'input': big},
      ),
    );
    final entries = await store.load();
    expect(entries.map((e) => e.id), ['big', 'e1']);
    expect(entries.first.values['input'], big);
  });
  test('Schlüssel nach STATE-008 mit Umschlag {v, data}', () async {
    final storage = InMemoryKeyValueStore();
    await HistoryStore(storage).add(_entry(1));
    expect(await storage.readStringList('v1/history/index'), ['e1']);
    expect(await storage.readString('v1/history/e1'), startsWith('{"v":1,'));
  });

  test(
    'kaputter Datensatz wird übersprungen, nicht erfunden (ERR-004)',
    () async {
      final storage = InMemoryKeyValueStore();
      final store = HistoryStore(storage);
      await store.add(_entry(1));
      await storage.writeString('v1/history/e1', '{"v":1,"data":{"id":""}}');
      expect(await store.load(), isEmpty);
    },
  );

  group('Aufräumen (Tage ODER Anzahl, 0 = aus)', () {
    final now = DateTime(2026, 3, 31);
    HistoryEntry old(String id, int daysAgo) => HistoryEntry(
      id: id,
      toolId: 'rotation_rot13',
      at: now.subtract(Duration(days: daysAgo)),
      summary: id,
      values: const {},
    );

    test('add räumt nicht auf; cleanUp nach Tagen und Anzahl', () async {
      final storage = InMemoryKeyValueStore();
      final store = HistoryStore(storage);
      await store.add(old('d40', 40));
      await store.add(old('d10', 10));
      await store.add(old('d1', 1));
      expect(
        await store.load(),
        hasLength(3),
      ); // nichts wurde beim Hinzufügen entfernt

      expect(await store.cleanUp(days: 0, entries: 0, now: now), 0);
      expect(await store.cleanUp(days: 30, entries: 0, now: now), 1);
      expect((await store.load()).map((e) => e.id), ['d1', 'd10']);
      expect(await storage.readString('v1/history/d40'), isNull);

      expect(await store.cleanUp(days: 0, entries: 1, now: now), 1);
      expect((await store.load()).map((e) => e.id), ['d1']);
      expect(await storage.readStringList('v1/history/index'), ['d1']);
    });

    test(
      'Standard-Anzahl 0: 1.500 Einträge bleiben nach cleanUp alle',
      () async {
        final storage = InMemoryKeyValueStore();
        final store = HistoryStore(storage);
        for (var i = 0; i < 1500; i++) {
          final entry = old('e$i', 1);
          await storage.writeString(
            'v1/history/e$i',
            jsonEncode({'v': 1, 'data': entry.toJson()}),
          );
        }
        await storage.writeStringList('v1/history/index', [
          for (var i = 0; i < 1500; i++) 'e$i',
        ]);
        const defaults = RetentionSettings();
        expect(
          await store.cleanUp(
            days: defaults.historyDays,
            entries: defaults.historyEntries,
            now: now,
          ),
          0,
        );
        expect(await store.load(), hasLength(1500));
      },
    );

    test('Start räumt auf, geänderte Einstellung räumt sofort auf', () async {
      final storage = InMemoryKeyValueStore();
      final services = inMemoryServices(now: () => now, storage: storage);
      await services.history.add(old('alt', 40)); // Standard: 30 Tage
      await services.history.add(old('neu', 2));
      await services.clipboard.add('x');

      await services.cleanUp(); // wie beim App-Start
      expect((await services.history.load()).map((e) => e.id), ['neu']);

      await services.history.add(old('mittel', 5));
      await services.saveRetention(
        const RetentionSettings(historyDays: 3, clipboardEntries: 1),
      );
      expect((await services.history.load()).map((e) => e.id), ['neu']);
      expect(
        await RetentionSettings.load(storage),
        isA<RetentionSettings>()
            .having((s) => s.historyDays, 'historyDays', 3)
            .having((s) => s.clipboardEntries, 'clipboardEntries', 1)
            .having((s) => s.clipboardDays, 'clipboardDays', 7),
      );
    });

    test('Zwischenablage: Start und Einstellungsänderung', () async {
      var clock = now;
      final services = inMemoryServices(now: () => clock);
      await services.clipboard.add('alt');
      clock = clock.add(const Duration(days: 8));
      await services.clipboard.add('neu');
      await services.cleanUp(); // Standard 7 Tage
      expect((await services.clipboard.load()).map((e) => e.text), ['neu']);

      await services.clipboard.add('zwei');
      await services.saveRetention(
        const RetentionSettings(clipboardEntries: 1),
      );
      expect((await services.clipboard.load()).map((e) => e.text), ['zwei']);
    });
  });
}
