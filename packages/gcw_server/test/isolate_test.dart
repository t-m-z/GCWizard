/// Tool-Läufe im Isolate (ADR-0053, RUN-034/035, BUILD-031).
///
/// Das Test-Tool `test_hang` rechnet **synchron und endlos** (kein
/// `checkpoint()`). Es steht nur in `hangCatalog`, nie im Produktkatalog.
/// `hangCatalog` ist eine Top-Level-Funktion, weil sie in den Isolate
/// gesendet wird.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_server/server.dart';
import 'package:gcw_server/src/isolate_run.dart';
import 'package:gcw_server/src/jobs.dart';
import 'package:test/test.dart';

const _hangDefinition = ToolDefinition(
  id: 'test_hang',
  titleKey: 'tool.test_hang',
  category: 'jobs',
  body: FormBody([]),
  timeLimit: Duration(milliseconds: 1000),
);

final class _HangTool extends CalcTool<Object?> {
  const _HangTool();

  @override
  ToolDefinition get definition => _hangDefinition;

  @override
  Object? create(FieldValues values) => null;

  @override
  Result<ToolOutput> run(Object? model, RunContext ctx) {
    var n = 0;
    while (true) {
      n++; // synchron, ohne checkpoint(): im selben Isolate nicht zu stoppen
      if (n < 0) return const Ok(TextOutput('nie'));
    }
  }
}

List<ToolEntry> hangCatalog() => [...toolEntries, const ToolEntry(_HangTool())];

Future<({HttpServer server, HttpClient client})> _serve(
  ServerConfig config,
) async {
  final server = await HttpServer.bind('127.0.0.1', 0);
  final api = GcwApi(config, catalog: hangCatalog);
  server.listen(api.handle);
  return (server: server, client: HttpClient());
}

Future<(int, Map<String, Object?>)> _call(
  ({HttpServer server, HttpClient client}) s,
  String method,
  String path, [
  Map<String, Object?>? body,
]) async {
  final request = await s.client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${s.server.port}$path'),
  );
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  final raw = await response.transform(utf8.decoder).join();
  final map = raw.isEmpty ? <String, Object?>{} : jsonDecode(raw) as Map;
  return (response.statusCode, map.cast<String, Object?>());
}

void main() {
  final hang = const ToolEntry(_HangTool());

  test(
    'Zeitlimit beendet ein synchrones Endlos-Tool; Server bleibt ansprechbar',
    () async {
      final s = await _serve(
        const ServerConfig(runSyncWait: Duration(seconds: 10)),
      );
      addTearDown(() async {
        s.client.close(force: true);
        await s.server.close(force: true);
      });
      final watch = Stopwatch()..start();
      final hanging = _call(s, 'POST', '/tools/test_hang', {}); // 1 s Limit
      // Währenddessen antwortet der Server anderen Anfragen sofort.
      final (healthStatus, _) = await _call(s, 'GET', '/health');
      final (rotStatus, rot) = await _call(s, 'POST', '/tools/rotation_rot13', {
        'mode': 'encode',
        'input': 'abc',
      });
      final others = watch.elapsed;
      expect(healthStatus, 200);
      expect(rotStatus, 200);
      expect(rot['type'], 'sections');
      expect(others, lessThan(const Duration(milliseconds: 900)));
      final (status, problem) = await hanging;
      expect(status, 504);
      expect(problem['code'], 'error_limit');
      expect(problem['limit'], 'time');
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    },
  );

  test('DELETE /jobs/<id> beendet den Isolate', () async {
    final s = await _serve(
      const ServerConfig(runSyncWait: Duration(milliseconds: 100)),
    );
    addTearDown(() async {
      s.client.close(force: true);
      await s.server.close(force: true);
    });
    final (status, job) = await _call(s, 'POST', '/tools/test_hang', {});
    expect(status, 202);
    final id = job['id']! as String;
    final (cancelStatus, cancelled) = await _call(s, 'DELETE', '/jobs/$id');
    expect(cancelStatus, 200);
    expect(cancelled['state'], 'cancelled');
    final (healthStatus, _) = await _call(s, 'GET', '/health');
    expect(healthStatus, 200);
  });

  test(
    'Registry: Abbruch und Limit beenden den Isolate wirklich (exited)',
    () async {
      final registry = JobRegistry(
        const ServerConfig(jobTimeout: Duration(milliseconds: 200)),
        catalog: hangCatalog,
      );
      final byLimit = registry.start(hang, {});
      await byLimit.finished.future;
      expect(byLimit.state, JobState.failed);
      expect(byLimit.error!.limitKind, LimitKind.time);
      await byLimit.exited.future.timeout(const Duration(seconds: 5));

      final byCancel = registry.start(hang, {});
      expect(await registry.cancel(byCancel), isTrue);
      expect(byCancel.state, JobState.cancelled);
      await byCancel.exited.future.timeout(const Duration(seconds: 5));
    },
  );

  test(
    'Isolate-Lauf liefert Fortschritt, Teilergebnis und Endergebnis',
    () async {
      final registry = JobRegistry(const ServerConfig(), catalog: hangCatalog);
      final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
      final job = registry.start(entry, {'limit': 20000});
      await job.finished.future;
      expect(job.state, JobState.done);
      expect((job.output! as NumberOutput).value, 20000);
      expect(job.partial, isA<NumberOutput>()); // RUN-029/033
      await job.exited.future.timeout(const Duration(seconds: 5));
    },
  );

  test(
    'ohne Isolate (GCW_ISOLATE=0) läuft derselbe Lauf im Server-Isolate',
    () async {
      final registry = JobRegistry(const ServerConfig(useIsolate: false));
      final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
      final job = registry.start(entry, {'limit': 2000});
      await job.finished.future;
      expect(job.state, JobState.done);
      expect(job.exited.isCompleted, isFalse);
    },
  );

  test('GCW_ISOLATE: Standard an, 0/false/off aus', () {
    expect(ServerConfig.fromEnvironment({}).useIsolate, isTrue);
    expect(
      ServerConfig.fromEnvironment({'GCW_ISOLATE': '1'}).useIsolate,
      isTrue,
    );
    for (final off in ['0', 'false', 'OFF']) {
      expect(
        ServerConfig.fromEnvironment({'GCW_ISOLATE': off}).useIsolate,
        isFalse,
      );
    }
  });

  test('Startkosten (Messung): Mittel je Lauf < 100 ms', () async {
    final registry = JobRegistry(const ServerConfig());
    final entry = toolEntries.firstWhere((e) => e.id == 'rotation_rot13');
    final values = {'mode': 'encode', 'input': 'abc'};
    await (registry.start(entry, values)).finished.future; // warm
    const n = 50;
    final watch = Stopwatch()..start();
    for (var i = 0; i < n; i++) {
      await registry.start(entry, values).finished.future;
    }
    final ms = watch.elapsedMicroseconds / n / 1000;
    // ignore: avoid_print
    print('Isolate-Lauf ROT-13: ${ms.toStringAsFixed(2)} ms je Lauf (n=$n)');
    expect(ms, lessThan(100));
  });

  test(
    'Isolate-Mechanismus: kill beendet eine Endlosschleife (onExit)',
    () async {
      final port = ReceivePort();
      final isolate = await spawnToolRun(
        port: port.sendPort,
        catalog: hangCatalog,
        toolId: 'test_hang',
        values: const {},
        assetRoot: 'packages/gcw_core',
      );
      isolate.kill(priority: Isolate.immediate);
      final first = await port.first.timeout(const Duration(seconds: 5));
      expect(first, isNull); // onExit, kein Ereignis
      port.close();
    },
  );
}
