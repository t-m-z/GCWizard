// Reine Funktion `shouldSwitchToManual` (RUN-023): keine Uhr, kein Timer.
// Die Schwellen sind Startwerte (A-27), darum prüfen die Fälle auch die
// benannten Konstanten und nicht nur Zahlen.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Duration d(int n) => Duration(milliseconds: n);

void main() {
  test('Startwerte sind 250 ms / 500 ms / 2 s / 2 Läufe', () {
    expect(liveDebounce, d(250));
    expect(runVisibleAfter, d(500));
    expect(slowRunThreshold, d(500));
    expect(slowRunHardLimit, const Duration(seconds: 2));
    expect(slowRunCount, 2);
  });

  final cases = <(String, List<Duration>, bool)>[
    ('keine Läufe', [], false),
    ('ein Ausreißer unter 2 s', [d(900)], false),
    ('zwei langsame in Folge', [d(900), d(700)], true),
    ('genau am Schwellwert zählt', [d(500), d(500)], true),
    ('knapp darunter zählt nicht', [d(499), d(900)], false),
    ('langsam, dann schnell', [d(900), d(100)], false),
    ('schnell, dann 2 s (hardLimit)', [d(50), d(2000)], true),
    ('ein einzelner Lauf ≥ 2 s', [d(2500)], true),
    ('alle schnell', [d(10), d(20), d(30)], false),
    ('nur die letzten zwei zählen', [d(900), d(100), d(600), d(600)], true),
    ('langsam, schnell, langsam', [d(900), d(100), d(600)], false),
  ];
  for (final (name, durations, expected) in cases) {
    test(name, () => expect(shouldSwitchToManual(durations), expected));
  }

  test('Parameter überschreiben die Startwerte', () {
    expect(
      shouldSwitchToManual(
        [d(100), d(100), d(100)],
        threshold: d(50),
        slowRuns: 3,
      ),
      isTrue,
    );
    expect(shouldSwitchToManual([d(900)], hardLimit: d(800)), isTrue);
  });
}
