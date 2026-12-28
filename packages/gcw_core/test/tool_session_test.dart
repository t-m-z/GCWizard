// Tests der ToolSession (RUN-016/017, RUN-020…024): Entprellung, Modus,
// `stale`, kein Zurückschalten auf live (Q-33), Lauf ohne Zuhörer.
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Duration ms(int n) => Duration(milliseconds: n);

/// Ein Lauf, der [n] ms dauert und `values['a']` zurückgibt.
ValuesRunFunction after(int n) =>
    (values, ctx) =>
        Future<Object>.delayed(ms(n), () => TextOutput('${values['a']}'));

ToolSession session(
  FakeAsync fa,
  ValuesRunFunction fn, {
  RunMode runMode = RunMode.auto,
}) => ToolSession(
  fn,
  runMode: runMode,
  controller: RunController(now: fa.getClock(DateTime(2026)).now),
);

String out(ToolSession s) => (s.controller.state.output as TextOutput).value;

void main() {
  test('auto: Entprellung, zwei Eingaben ergeben einen Lauf (RUN-021)', () {
    fakeAsync((fa) {
      final s = session(fa, after(100));
      var runs = 0;
      s.controller.states.listen((st) {
        if (st.phase == RunPhase.running) runs++;
      });
      s.inputChanged({'a': 1});
      fa.elapse(ms(100));
      s.inputChanged({'a': 2});
      fa.elapse(ms(249));
      expect(runs, 0); // noch nicht entprellt
      fa.elapse(ms(1));
      expect(runs, 1);
      fa.elapse(ms(100));
      expect(out(s), '2');
      s.dispose();
    });
  });

  test('auto: neue Eingabe bricht den laufenden Lauf ab', () {
    fakeAsync((fa) {
      final s = session(fa, after(1000));
      s.inputChanged({'a': 1});
      fa.elapse(ms(250 + 300)); // Lauf 1 läuft seit 300 ms
      s.inputChanged({'a': 2});
      fa.elapse(ms(250));
      fa.elapse(ms(1000));
      expect(out(s), '2');
      expect(s.mode, RunMode.auto); // 300-ms-Abbruch zählt nicht als langsam
      s.dispose();
    });
  });

  test('ein langsamer Lauf bleibt ein Ausreißer, Modus bleibt auto', () {
    fakeAsync((fa) {
      final s = session(fa, after(700));
      s.inputChanged({'a': 1});
      fa.elapse(ms(250 + 700));
      expect(s.controller.state.phase, RunPhase.done);
      expect(s.mode, RunMode.auto);
      expect(s.switchedToManual, isFalse);
      s.dispose();
    });
  });

  test('zwei langsame Läufe schalten die Sitzung auf manual (RUN-024)', () {
    fakeAsync((fa) {
      final s = session(fa, after(700));
      s.inputChanged({'a': 1});
      fa.elapse(ms(250 + 700));
      s.inputChanged({'a': 2});
      fa.elapse(ms(250 + 500)); // 2. Lauf wird sichtbar → Wechsel
      expect(s.mode, RunMode.manual);
      expect(s.switchedToManual, isTrue);
      fa.elapse(ms(300));
      expect(out(s), '2'); // der laufende Lauf wird zu Ende geführt

      s.inputChanged({'a': 3});
      fa.elapse(ms(5000));
      expect(s.stale, isTrue); // nicht gerechnet, nur markiert
      expect(out(s), '2');
      s.runNow();
      expect(s.stale, isFalse);
      fa.elapse(ms(700));
      expect(out(s), '3');
      s.dispose();
    });
  });

  test('ein Lauf ≥ 2 s schaltet sofort um (hardLimit)', () {
    fakeAsync((fa) {
      final s = session(fa, after(2100));
      s.inputChanged({'a': 1});
      fa.elapse(ms(250 + 2100));
      expect(s.mode, RunMode.manual);
      s.dispose();
    });
  });

  test('kein Zurückschalten auf live, auch nach schnellen Läufen (Q-33)', () {
    fakeAsync((fa) {
      final s = session(fa, after(10), runMode: RunMode.manual);
      for (var i = 0; i < 3; i++) {
        s.inputChanged({'a': i});
        s.runNow();
        fa.elapse(ms(20));
      }
      expect(s.mode, RunMode.manual);
      s.inputChanged({'a': 9});
      fa.elapse(ms(1000));
      expect(s.stale, isTrue);
      expect(out(s), '2');
      s.dispose();
    });
  });

  test('runMode manual von Anfang an: nichts läuft ohne Knopf (RUN-022)', () {
    fakeAsync((fa) {
      final s = session(fa, after(10), runMode: RunMode.manual);
      s.inputChanged({'a': 1});
      fa.elapse(ms(1000));
      expect(s.controller.state.phase, RunPhase.idle);
      expect(s.stale, isTrue);
      expect(s.switchedToManual, isFalse); // war nie umgeschaltet
      s.runNow();
      fa.elapse(ms(10));
      expect(out(s), '1');
      s.dispose();
    });
  });

  test('manual: Eingabe während des Laufs markiert nur stale', () {
    fakeAsync((fa) {
      final s = session(fa, after(100), runMode: RunMode.manual);
      s.inputChanged({'a': 1});
      s.runNow();
      s.inputChanged({'a': 2}); // während des Laufs
      fa.elapse(ms(100));
      expect(out(s), '1');
      expect(s.stale, isTrue);
      s.dispose();
    });
  });

  test('Lauf geht weiter ohne Zuhörer (Tab-Wechsel, RUN-016)', () {
    fakeAsync((fa) {
      final s = session(fa, after(1000), runMode: RunMode.manual);
      s.inputChanged({'a': 7});
      final seen = <RunPhase>[];
      var sub = s.controller.states.listen((st) => seen.add(st.phase));
      s.runNow();
      fa.elapse(ms(300));
      sub.cancel(); // das Widget wird entsorgt
      fa.elapse(ms(500));
      expect(s.controller.state.phase, RunPhase.runningVisible);

      // Wieder anhängen: Stand per Getter, Rest per Stream.
      final seen2 = <RunPhase>[s.controller.state.phase];
      sub = s.controller.states.listen((st) => seen2.add(st.phase));
      fa.elapse(ms(300));
      expect(seen2, [RunPhase.runningVisible, RunPhase.done]);
      expect(out(s), '7');
      expect(seen, [RunPhase.running]); // der alte Zuhörer sah nichts mehr
      sub.cancel();
      s.dispose();
    });
  });

  test('Tab schließen (dispose) bricht den Lauf ab (RUN-017)', () {
    fakeAsync((fa) {
      var cancelled = false;
      final s = session(fa, (values, ctx) async {
        await Future<void>.delayed(ms(300));
        try {
          await ctx.checkpoint();
        } on RunCancelled {
          cancelled = true;
          rethrow;
        }
        return const TextOutput('x');
      }, runMode: RunMode.manual);
      s.runNow();
      fa.elapse(ms(100));
      s.dispose();
      fa.elapse(ms(300));
      expect(cancelled, isTrue);
    });
  });

  test('clear: wartender Lauf entfällt, Ergebnis weg, nicht stale', () {
    fakeAsync((fa) {
      final s = session(fa, after(10));
      s.inputChanged({'a': 1});
      fa.elapse(ms(300));
      expect(out(s), '1');
      s.inputChanged({'a': 2}); // Entprellung läuft noch
      s.clear();
      fa.elapse(ms(500));
      expect(s.controller.state.phase, RunPhase.idle);
      expect(s.stale, isFalse);
      s.dispose();
    });
  });
}
