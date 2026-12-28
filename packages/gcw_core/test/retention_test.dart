// Aufräumregel (Tage ODER Anzahl, 0 = aus), reines Dart mit festgesetzter Uhr.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 3, 31);
  DateTime ago(int days) => now.subtract(Duration(days: days));

  /// Einträge als (Name, Zeit); Liste „neueste zuerst“.
  List<(String, DateTime)> sample() => [
    ('a', ago(1)),
    ('b', ago(5)),
    ('c', ago(10)),
    ('d', ago(40)),
  ];

  List<String> drops(
    List<(String, DateTime)> items, {
    int days = 0,
    int entries = 0,
    DateTime? at,
  }) => [
    for (final e in retentionDrops(
      items,
      timeOf: (e) => e.$2,
      days: days,
      entries: entries,
      now: at ?? now,
    ))
      e.$1,
  ];

  test('nur Tage: ältere fallen weg, genau auf der Grenze bleibt', () {
    expect(drops(sample(), days: 7), ['c', 'd']);
    expect(drops([('x', ago(7))], days: 7), isEmpty);
  });

  test('nur Anzahl: nur die neuesten Y bleiben', () {
    expect(drops(sample(), entries: 2), ['c', 'd']);
    expect(drops(sample(), entries: 4), isEmpty);
    expect(drops(sample(), entries: 99), isEmpty);
  });

  test('beide Kriterien: es genügt, eines zu verletzen', () {
    expect(drops(sample(), days: 7, entries: 3), ['c', 'd']); // Tage greifen
    expect(drops(sample(), days: 30, entries: 1), ['b', 'c', 'd']); // Anzahl
  });

  test('0 und negative Werte = aus', () {
    expect(drops(sample()), isEmpty);
    expect(drops(sample(), days: -1, entries: -5), isEmpty);
  });

  test('Reihenfolge: unsortierte Eingabe, Ergebnis in Eingabereihenfolge', () {
    final shuffled = [sample()[2], sample()[0], sample()[3], sample()[1]];
    expect(drops(shuffled, entries: 2), ['c', 'd']);
  });

  test('gleicher Zeitstempel: frühere Listenposition gilt als neuer', () {
    final t = ago(1);
    final tied = [('p', t), ('q', t), ('r', t)];
    expect(drops(tied, entries: 2), ['r']);
  });

  test('leere Liste', () {
    expect(drops(const [], days: 3, entries: 3), isEmpty);
  });

  test('Uhr als Parameter: später ist mehr zu alt', () {
    expect(drops(sample(), days: 7), ['c', 'd']);
    expect(drops(sample(), days: 7, at: now.add(const Duration(days: 5))), [
      'b',
      'c',
      'd',
    ]);
  });
}
