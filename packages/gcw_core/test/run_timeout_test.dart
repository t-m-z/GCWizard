// RUN-019: Zeitlimit eines Laufs (Standard 30 s, je Tool überstimmbar).
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Duration ms(int n) => Duration(milliseconds: n);

/// Ein Tool, das in kurzen Schritten rechnet und an `checkpoint()` hält.
Future<Object> _loop(RunContext ctx, void Function() onEnd) async {
  try {
    for (;;) {
      await Future<void>.delayed(ms(100));
      await ctx.checkpoint();
    }
  } finally {
    onEnd();
  }
}

void main() {
  test('Standard: nach 30 s endet der Lauf mit limit/time (RUN-019)', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      var ended = false;
      c.start((ctx) => _loop(ctx, () => ended = true));
      fa.elapse(const Duration(seconds: 29));
      expect(c.state.isRunning, isTrue);
      fa.elapse(const Duration(seconds: 1, milliseconds: 1));
      expect(c.state.phase, RunPhase.error);
      expect(c.state.error!.kind, ErrorKind.limit);
      expect(c.state.error!.limitKind, LimitKind.time);
      fa.elapse(ms(200));
      expect(ended, isTrue); // das Tool hat an checkpoint() angehalten
      c.dispose();
    });
  });

  test('start(limit:) überstimmt das Standardlimit', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      c.start((ctx) => _loop(ctx, () {}), limit: ms(250));
      fa.elapse(ms(200));
      expect(c.state.isRunning, isTrue);
      fa.elapse(ms(100));
      expect(c.state.error?.limitKind, LimitKind.time);
      c.dispose();
    });
  });

  test('ein rechtzeitig beendeter Lauf bleibt ohne Fehler', () {
    fakeAsync((fa) {
      final c = RunController(now: fa.getClock(DateTime(2026)).now);
      c.start(
        (ctx) => Future<Object>.delayed(ms(10), () => const TextOutput('ok')),
      );
      fa.elapse(const Duration(seconds: 31));
      expect(c.state.phase, RunPhase.done);
      c.dispose();
    });
  });

  test('ToolEntry.timeLimit: Standard 30 s ohne Angabe in der Definition', () {
    for (final entry in toolEntries) {
      expect(
        entry.timeLimit,
        entry.definition.timeLimit ?? defaultTimeLimit,
        reason: entry.id,
      );
    }
    expect(defaultTimeLimit, const Duration(seconds: 30));
  });
}
