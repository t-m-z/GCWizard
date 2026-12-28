// Teilergebnisse über den Lauf-Vertrag (RUN-031…033, ADR-0052, A-29):
// `ctx.partial(output)` am Beispiel `slow_counter`.
import 'package:fake_async/fake_async.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Duration ms(int n) => Duration(milliseconds: n);

void main() {
  final slow = toolEntries.firstWhere((e) => e.id == 'slow_counter');

  /// Lauf, der zwei Teilergebnisse meldet und danach noch [tail] weiterläuft.
  RunFunction partialRun(Duration tail) => (ctx) async {
    ctx.partial(const TextOutput('teil-1'));
    await Future<void>.delayed(ms(700));
    ctx.partial(const TextOutput('teil-2'));
    await Future<void>.delayed(tail);
    return const TextOutput('fertig');
  };

  test('ctx.partial → RunPartial; nur das letzte zählt (RUN-031)', () {
    final events = <RunEvent>[];
    final ctx = RunContext(onEvent: events.add);
    ctx
      ..partial(const NumberOutput(1))
      ..partial(const NumberOutput(2));
    expect(events.whereType<RunPartial>(), hasLength(2));
    final c = RunController();
    c.start((ctx) {
      ctx.partial(const NumberOutput(1));
      ctx.partial(const NumberOutput(2));
      return Future<Object>.delayed(ms(10), () => const NumberOutput(3));
    });
    expect((c.state.partial! as NumberOutput).value, 2);
    c.dispose();
  });

  test('slow_counter meldet Teilergebnisse, der Strom nur das Ende', () async {
    final seen = <RunEvent>[];
    final ctx = RunContext(onEvent: seen.add);
    final events = await slow.runValues({'limit': 2500}, ctx).toList();
    expect(events.single, isA<RunDone>());
    expect(
      [
        for (final p in seen.whereType<RunPartial>())
          (p.output as NumberOutput).value,
      ],
      [0, 1000, 2000],
    );
  });

  test('sichtbar: Teilergebnis im Zustand; Ende ersetzt es (RUN-032)', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      final phases = <RunState>[];
      c.states.listen(phases.add);
      c.start(partialRun(ms(200)));
      fa.elapse(ms(600));
      expect(c.state.phase, RunPhase.runningVisible);
      expect((c.state.partial! as TextOutput).value, 'teil-1');
      fa.elapse(ms(100)); // t = 700
      expect((c.state.partial! as TextOutput).value, 'teil-2');
      fa.elapse(ms(300));
      expect(c.state.phase, RunPhase.done);
      expect((c.state.output! as TextOutput).value, 'fertig');
      expect(
        c.state.partial,
        isNull,
        reason: 'Endzustand trägt kein Teilergebnis',
      );
      c.dispose();
    });
  });

  test('Abbruch verwirft das Teilergebnis, kein Fehler (RUN-032, RUN-015)', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      c.start(partialRun(ms(5000)));
      fa.elapse(ms(800));
      expect(c.state.partial, isNotNull);
      c.cancel();
      expect(c.state.phase, RunPhase.cancelled);
      expect(c.state.partial, isNull);
      expect(c.state.output, isNull);
      expect(c.state.error, isNull);
      fa.elapse(ms(6000)); // das späte Ende des alten Laufs ändert nichts
      expect(c.state.phase, RunPhase.cancelled);
      c.dispose();
    });
  });

  test('Fehler und Zeitlimit lassen kein Teilergebnis stehen (RUN-032)', () {
    fakeAsync((fa) {
      final c = RunController(
        now: fa.getClock(DateTime(2026)).now,
        timeLimit: ms(900),
      );
      c.start(partialRun(ms(5000)));
      fa.elapse(ms(800));
      expect(c.state.partial, isNotNull);
      fa.elapse(ms(200));
      expect(c.state.phase, RunPhase.error);
      expect(c.state.error!.limitKind, LimitKind.time);
      expect(c.state.partial, isNull);
      c.dispose();
    });
  });

  test('Teilergebnis nach dem Ende wird ignoriert (RUN-031)', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      late RunContext captured;
      c.start((ctx) {
        captured = ctx;
        return const TextOutput('fertig');
      });
      fa.flushMicrotasks();
      expect(c.state.phase, RunPhase.done);
      captured.partial(const TextOutput('zu spät'));
      expect(c.state.partial, isNull);
      expect((c.state.output! as TextOutput).value, 'fertig');
      c.dispose();
    });
  });
}
