// Kooperativer Haltepunkt und Lauf-Vertrag eines Tools (RUN-001, RUN-005,
// RUN-007, RUN-009, RUN-015, RUN-018). Echte Zeit nur dort, wo `Stopwatch`
// (nicht `fake_async`) die Arbeit misst; jeder Fall bleibt unter ca. 100 ms.
import 'dart:async';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

/// Ein Tool, das absichtlich fehlschlägt (RUN-018).
final class _Boom extends CalcTool<int> {
  const _Boom();

  @override
  ToolDefinition get definition => const ToolDefinition(
    id: 'boom',
    titleKey: 'tool.boom',
    category: 'test',
    body: FormBody([]),
  );

  @override
  int create(FieldValues values) => 0;

  @override
  Result<ToolOutput> run(int model, RunContext ctx) =>
      throw StateError('kaputt');
}

ToolEntry get _slow => toolEntries.firstWhere((e) => e.id == 'slow_counter');

void main() {
  group('checkpoint', () {
    test('wirft nach cancel() RunCancelled (RUN-007)', () async {
      final ctx = RunContext();
      await ctx.checkpoint(); // läuft durch
      ctx.cancel();
      expect(ctx.isCancelled, isTrue);
      await expectLater(ctx.checkpoint(), throwsA(isA<RunCancelled>()));
    });

    test('gibt nach einer Arbeitsscheibe dem Event-Loop Luft', () async {
      final ctx = RunContext(slice: const Duration(milliseconds: 2));
      var timerFired = false;
      Timer(Duration.zero, () => timerFired = true);
      final sw = Stopwatch()..start();
      while (sw.elapsedMilliseconds < 5) {} // Arbeit ohne Yield
      expect(timerFired, isFalse);
      await ctx.checkpoint();
      expect(timerFired, isTrue); // der Timer kam dazwischen
    });

    test('Abbruch während des Yields wird bemerkt', () async {
      final ctx = RunContext(slice: Duration.zero);
      final pending = ctx.checkpoint();
      ctx.cancel();
      await expectLater(pending, throwsA(isA<RunCancelled>()));
    });
  });

  group('ToolEntry.runValues', () {
    test(
      'Fortschritt kommt über ctx, der Strom endet mit einem RunDone',
      () async {
        final reported = <RunEvent>[];
        final ctx = RunContext(onEvent: reported.add);
        final events = await _slow.runValues({'limit': 2500}, ctx).toList();
        expect(events, hasLength(1));
        expect(events.single, isA<RunDone>());
        final progress = reported.whereType<RunProgress>().toList();
        expect(progress.map((p) => p.done), [0, 1000, 2000]);
        expect(progress.every((p) => p.total == 2500), isTrue);
        // Teilergebnisse laufen über denselben Weg (RUN-031), nie im Strom.
        final partials = reported.whereType<RunPartial>().toList();
        expect(
          [for (final p in partials) (p.output as NumberOutput).value],
          [0, 1000, 2000],
        );
      },
    );

    test(
      'Abbruch am Haltepunkt: Strom endet ohne Ereignis (RUN-015)',
      () async {
        final ctx = RunContext()..cancel();
        final events = await _slow.runValues({'limit': 1000000}, ctx).toList();
        expect(events, isEmpty); // weder RunDone noch RunError
      },
    );

    test('Eingabefehler → ein RunError, kein Wurf', () async {
      final events = await _slow.runValues({'limit': 0}, RunContext()).toList();
      expect(events.single, isA<RunError>());
      expect((events.single as RunError).error.kind, ErrorKind.input);
    });

    test(
      'unerwarteter Fehler → RunError(error_internal) mit cause (RUN-018)',
      () async {
        final events = await const ToolEntry(_Boom())
            .runValues({}, RunContext())
            .toList();
        final error = events.single as RunError;
        expect(error.error.code, 'error_internal');
        expect(error.error.kind, ErrorKind.internal);
        expect(error.cause, isA<StateError>());
        expect(error.stack, isNotNull);
      },
    );

    test('ohne ctx-Nutzung läuft jedes Tool unverändert (RUN-001)', () async {
      final rot = toolEntries.firstWhere((e) => e.id == 'rotation_rot13');
      final events = await rot.runValues({
        'input': 'abc',
      }, RunContext(catalogs: catalogs)).toList();
      expect(events.single, isA<RunDone>());
    });
  });

  test('slow_counter ist ein normales CalcTool mit runMode manual', () {
    expect(_slow.tool, isA<CalcTool<Object?>>());
    expect(_slow.definition.runMode, RunMode.manual);
    expect(
      toolEntries
          .where((e) => e.id != 'slow_counter')
          // Ein großer Bereich rechnet lange (RUN-020).
          .where((e) => e.id != 'numbersequence_range')
          // Alle drei probieren viele Schlüssel oder Texte durch.
          .where((e) => e.id != 'hashes_hashbreaker')
          .where((e) => e.id != 'vigenerebreaker')
          .where((e) => e.id != 'substitutionbreaker')
          // Ein halb getipptes Skript soll nicht laufen.
          .where((e) => e.id != 'gcwizard_script')
          // Eine große Cartridge braucht Sekunden.
          .where((e) => e.id != 'wherigo')
          .map((e) => e.definition.runMode),
      everyElement(RunMode.auto),
    );
  });
}
