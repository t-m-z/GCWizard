// Tests des RunController (TEST-031, RUN-012…016, RUN-018): alles unter
// `fake_async`, keine echten Wartezeiten. `now` bekommt die gefälschte Uhr,
// sonst sähe der Controller keine verstrichene Zeit.
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Duration ms(int n) => Duration(milliseconds: n);

const _ok = TextOutput('ok');

/// Ein Testlauf mit gefälschter Zeit; `seen` sammelt alle Phasen.
T fake<T>(T Function(FakeAsync fa, RunController c, List<RunPhase> seen) body) {
  late T result;
  fakeAsync((fa) {
    final c = RunController(now: fa.getClock(DateTime(2026)).now);
    final seen = <RunPhase>[];
    c.states.listen((s) => seen.add(s.phase));
    result = body(fa, c, seen);
    c.dispose();
  });
  return result;
}

FutureOr<Object> _delayed(int n) => Future<Object>.delayed(ms(n), () => _ok);

void main() {
  test('sofort fertig (sync): nie sichtbar, kein Timer übrig', () {
    fake((fa, c, seen) {
      c.start((ctx) => _ok);
      fa.flushMicrotasks();
      expect(seen, [RunPhase.running, RunPhase.done]);
      expect((c.state.output as TextOutput).value, 'ok');
      expect(fa.pendingTimers, isEmpty);
    });
  });

  test('Future 400 ms bleibt still', () {
    fake((fa, c, seen) {
      c.start((ctx) => _delayed(400));
      fa.elapse(ms(400));
      expect(seen, [RunPhase.running, RunPhase.done]);
      expect(c.durations.single, ms(400));
    });
  });

  test('Future 600 ms wird nach 500 ms sichtbar (RUN-013)', () {
    fake((fa, c, seen) {
      c.start((ctx) => _delayed(600));
      fa.elapse(ms(499));
      expect(c.state.phase, RunPhase.running);
      fa.elapse(ms(1));
      expect(c.state.phase, RunPhase.runningVisible);
      fa.elapse(ms(100));
      expect(seen, [RunPhase.running, RunPhase.runningVisible, RunPhase.done]);
    });
  });

  Stream<RunEvent> determinate(RunContext ctx) async* {
    for (var i = 1; i <= 4; i++) {
      await Future<void>.delayed(ms(200));
      yield RunProgress(i, total: 4);
      if (i == 3) yield const RunPartial(TextOutput('teil'));
    }
    yield const RunDone(TextOutput('fertig'));
  }

  test('Stream: bestimmter Fortschritt und Teilergebnis', () {
    fake((fa, c, seen) {
      c.start(determinate);
      fa.elapse(ms(300));
      expect(c.state.phase, RunPhase.running); // < 500 ms still
      expect(c.state.progress!.done, 1);
      fa.elapse(ms(400)); // t = 700
      expect(c.state.phase, RunPhase.runningVisible);
      expect(c.state.progress!.total, 4);
      expect((c.state.partial as TextOutput).value, 'teil');
      fa.elapse(ms(300));
      expect((c.state.output as TextOutput).value, 'fertig');
    });
  });

  test('unbestimmter Fortschritt über ctx (total == null)', () {
    fake((fa, c, seen) {
      c.start((ctx) async {
        ctx.progressIndeterminate(7);
        await Future<void>.delayed(ms(700));
        return _ok;
      });
      fa.elapse(ms(600));
      expect(c.state.phase, RunPhase.runningVisible);
      expect(c.state.progress!.isIndeterminate, isTrue);
      expect(c.state.progress!.done, 7);
    });
  });

  test('Abbruch ohne Fortschrittsschritte; kein Fehler (RUN-015)', () {
    fake((fa, c, seen) {
      var iterations = 0;
      var ended = false;
      c.start((ctx) async {
        try {
          for (;;) {
            await Future<void>.delayed(ms(10));
            await ctx.checkpoint(); // keine progress()-Aufrufe
            iterations++;
          }
        } finally {
          ended = true;
        }
      });
      fa.elapse(ms(55));
      expect(iterations, 5);
      c.cancel();
      expect(c.state.phase, RunPhase.cancelled);
      expect(c.state.error, isNull);
      fa.elapse(ms(20));
      expect(ended, isTrue); // die Schleife hat sich selbst beendet
      expect(iterations, 5);
      expect(c.state.phase, RunPhase.cancelled); // RunCancelled ist kein Fehler
    });
  });

  test('neuester Lauf gewinnt, der alte wird abgebrochen (RUN-014)', () {
    fake((fa, c, seen) {
      var oldCancelled = false;
      c.start((ctx) async {
        await Future<void>.delayed(ms(300));
        try {
          await ctx.checkpoint();
        } on RunCancelled {
          oldCancelled = true;
          rethrow;
        }
        return const TextOutput('alt');
      });
      fa.elapse(ms(100));
      c.start((ctx) => Future<Object>.delayed(ms(50), () => _ok));
      fa.elapse(ms(500));
      expect((c.state.output as TextOutput).value, 'ok');
      expect(oldCancelled, isTrue);
      expect(seen.where((p) => p == RunPhase.done), hasLength(1));
    });
  });

  test('genau ein RunDone: spätere Ereignisse werden ignoriert (RUN-005)', () {
    fake((fa, c, seen) {
      Stream<RunEvent> twice(RunContext ctx) async* {
        yield const RunDone(TextOutput('eins'));
        yield const RunDone(TextOutput('zwei'));
      }

      c.start(twice);
      fa.flushMicrotasks();
      expect((c.state.output as TextOutput).value, 'eins');
      expect(seen.where((p) => p == RunPhase.done), hasLength(1));
    });
  });

  test('Strom ohne RunDone/RunError → error_internal (RUN-005)', () {
    fake((fa, c, seen) {
      c.start((ctx) => const Stream<RunEvent>.empty());
      fa.flushMicrotasks();
      expect(c.state.phase, RunPhase.error);
      expect(c.state.error!.code, 'error_internal');
    });
  });

  test('Err-Ergebnis → Zustand error mit typisiertem Fehler', () {
    fake((fa, c, seen) {
      c.start((ctx) => const Err<ToolOutput>(AppException('error_x')));
      expect(c.state.phase, RunPhase.error);
      expect(c.state.error!.code, 'error_x');
    });
  });

  test('unerwarteter Fehler → error_internal und Meldung (RUN-018)', () {
    final reported = <Object>[];
    fakeAsync((fa) {
      final c = RunController(
        now: fa.getClock(DateTime(2026)).now,
        onInternalError: (cause, stack) => reported.add(cause),
      );
      c.start((ctx) => throw StateError('sync')); // synchron
      expect(c.state.error!.kind, ErrorKind.internal);
      c.start((ctx) async {
        await Future<void>.delayed(ms(700));
        throw FormatException('async');
      });
      fa.elapse(ms(800));
      expect(c.state.phase, RunPhase.error);
      expect(c.state.error!.code, 'error_internal');
      expect(reported, [isA<StateError>(), isA<FormatException>()]);
      c.dispose();
    });
  });

  test('Laufzeiten werden festgehalten (Grundlage von RUN-023)', () {
    fake((fa, c, seen) {
      c.start((ctx) => _delayed(300));
      fa.elapse(ms(300));
      c.start((ctx) => _delayed(700));
      fa.elapse(ms(700));
      expect(c.durations, [ms(300), ms(700)]);
    });
  });

  test('reset: zurück auf idle, spätes Ergebnis des alten Laufs verworfen', () {
    fake((fa, c, seen) {
      c.start((ctx) => _delayed(300));
      c.reset();
      expect(c.state.phase, RunPhase.idle);
      fa.elapse(ms(400));
      expect(c.state.phase, RunPhase.idle);
    });
  });

  // R6-3: Auch ein Codec kann (nur in einer Richtung) lange laufen. Er bekommt
  // denselben ctx wie ein CalcTool; die Tool-Art ändert sich dafür nicht.
  test(
    'Codec: langsame Richtung wird sichtbar und ist abbrechbar (ADR-0044)',
    () {
      fake((fa, c, seen) {
        const entry = ToolEntry(_SlowDecodeCodec());
        c.start(
          (ctx) => entry.runValues({'input': 'x', 'mode': 'decode'}, ctx),
        );
        fa.elapse(ms(600));
        expect(c.state.phase, RunPhase.runningVisible);
        c.cancel();
        fa.elapse(ms(100));
        expect(c.state.phase, isNot(RunPhase.error));
        c.start(
          (ctx) => entry.runValues({'input': 'x', 'mode': 'encode'}, ctx),
        );
        fa.flushMicrotasks();
        expect(
          (c.state.output as TextOutput).value,
          'enc:x',
        ); // schnelle Richtung
      });
    },
  );

  test('Lauf eines ToolEntry: Fortschritt über ctx, Ende über den Strom', () {
    fake((fa, c, seen) {
      final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
      c.start((ctx) => entry.runValues({'limit': 2500}, ctx));
      // `checkpoint()` misst echte Zeit: Auf einem beschäftigten Rechner macht
      // der Lauf Pausen, und die brauchen die Uhr des Tests.
      fa.elapse(ms(100));
      expect(c.state.phase, RunPhase.done);
      expect((c.state.output as NumberOutput).value, 2500);
    });
  });
}

/// Nur für den Test: Encode ist sofort fertig, Decode rechnet „lange“ und
/// prüft dabei `ctx.checkpoint()` (kooperativer Abbruch, RUN-007).
final class _SlowDecodeCodec extends CodecTool<String> {
  const _SlowDecodeCodec();

  @override
  ToolDefinition get definition => const ToolDefinition(
    id: 'test_slow_codec',
    titleKey: 'tool.test_slow_codec',
    category: 'test',
    codec: true,
    body: FormBody([FieldSpec('input', 'input', TextFieldKind())]),
  );

  @override
  String create(FieldValues values) => values.text('input');

  @override
  Result<ToolOutput> encode(String model, RunContext ctx) =>
      Ok(TextOutput('enc:$model'));

  @override
  Future<Result<ToolOutput>> decode(String model, RunContext ctx) async {
    for (var i = 0; i < 1000; i++) {
      await Future<void>.delayed(ms(10));
      await ctx.checkpoint();
    }
    return Ok(TextOutput('dec:$model'));
  }
}
