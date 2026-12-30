// App-Zwischenablage (STATE-030, STATE-039, ui:ST-131–134).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  late DateTime now;
  late ClipboardService service;
  var counter = 0;

  setUp(() {
    now = DateTime.utc(2026, 1, 10);
    service = ClipboardService(
      InMemoryKeyValueStore(),
      now: () => now,
      newId: () => 'c${counter++}',
    );
  });

  test('neueste zuerst, doppelter Text rückt nach vorn', () async {
    await service.add('a');
    await service.add('b');
    final entries = await service.add('a');
    expect(entries.map((e) => e.text), ['a', 'b']);
  });

  test('keine Mengengrenze: alle Einträge bleiben, neueste zuerst', () async {
    for (var i = 0; i < 1500; i++) {
      await service.add('t$i');
    }
    final entries = await service.load();
    expect(entries, hasLength(1500));
    expect(entries.first.text, 't1499');
    expect(entries.last.text, 't0');
    // Standard für Anzahl ist 0 (aus): Aufräumen nach Tagen lässt alle stehen.
    expect(await service.cleanUp(days: 7, entries: 0), 0);
    expect(await service.load(), hasLength(1500));
  });

  test('Einträge von anderswo reihen sich nach ihrer Zeit ein', () async {
    await service.add('a');
    final entries = await service.addAll([
      ClipboardEntry('x', 'alt', now.subtract(const Duration(hours: 2))),
      ClipboardEntry('y', 'a', now.subtract(const Duration(hours: 1))),
      ClipboardEntry('z', '', now),
      ClipboardEntry('w', 'neu', now.add(const Duration(hours: 1))),
    ]);
    expect(entries.map((e) => e.text), ['neu', 'a', 'alt']);
    expect(entries[1].created, now);
    expect(await service.load(), hasLength(3));
  });

  test('ändern behält Platz und Zeit, doppelter Text entfällt', () async {
    for (final text in ['a', 'b', 'c']) {
      await service.add(text);
      now = now.add(const Duration(hours: 1));
    }
    final b = (await service.load())[1];
    final changed = await service.update(b.id, 'neu');
    expect(changed.map((e) => e.text), ['c', 'neu', 'a']);
    expect(changed[1].created, b.created);
    await service.update(b.id, 'a');
    expect((await service.load()).map((e) => e.text), ['c', 'a']);
    await service.update(b.id, '');
    await service.update('gibt es nicht', 'x');
    expect((await service.load()).map((e) => e.text), ['c', 'a']);
  });

  test(
    'löschen entfernt genau diesen Eintrag, auch nach neuem Lesen',
    () async {
      await service.add('a');
      final id = (await service.add('b')).first.id;
      await service.remove(id);
      expect((await service.load()).map((e) => e.text), ['a']);
      expect((await service.add('c')).map((e) => e.text), ['c', 'a']);
    },
  );

  test('cleanUp nach Tagen: ältere fallen weg, 0 = aus', () async {
    await service.add('alt');
    now = now.add(const Duration(days: 8));
    await service.add('neu');
    expect(await service.cleanUp(days: 0, entries: 0), 0);
    expect(await service.load(), hasLength(2));
    expect(await service.cleanUp(days: 7, entries: 0), 1);
    expect((await service.load()).map((e) => e.text), ['neu']);
  });

  test('cleanUp nach Anzahl und add räumt nicht auf', () async {
    for (var i = 0; i < 5; i++) {
      await service.add('t$i');
    }
    now = now.add(const Duration(days: 100)); // alles „alt“, add räumt nicht
    final afterAdd = await service.add('t5');
    expect(afterAdd, hasLength(6));
    expect(await service.cleanUp(days: 0, entries: 2), 4);
    expect((await service.load()).map((e) => e.text), ['t5', 't4']);
  });
  test('langer Text wird nicht gekürzt', () async {
    final long = 'x' * (100 * 1024);
    final entries = await service.add(long);
    expect(entries.first.text, long);
  });
}
