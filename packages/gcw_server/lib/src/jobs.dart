/// Lauf-Verwaltung des Servers (ADR-0044, RUN-028/029, JOB-018–026).
///
/// Jeder Lauf ist ein `Job`. Endet er innerhalb der Wartezeit
/// (`ServerConfig.runSyncWait`), antwortet der Server direkt und vergisst den
/// Job. Sonst wird er **befördert**: Der Client bekommt sofort `202` mit einer
/// Job-ID und fragt den Zustand später ab. Der Tool-Autor deklariert dafür
/// nichts. Jobs leben nur im Arbeitsspeicher (A-22).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:gcw_core/gcw_core.dart';

import 'config.dart';
import 'isolate_run.dart';

/// `running` → `done` | `failed` | `cancelled` (JOB-018).
enum JobState { running, done, failed, cancelled }

/// Zustand eines Jobs. Wird nur von [JobRegistry] verändert.
final class Job {
  Job(this.id, this.entry, this.ctx);

  final String id;
  final ToolEntry entry;

  /// Kontext des Laufs; `ctx.cancel()` stoppt das Tool an `checkpoint()`.
  final RunContext ctx;
  JobState state = JobState.running;
  int done = 0;
  int? total;

  /// Endergebnis; nur bei `done` gesetzt (RUN-029).
  ToolOutput? output;

  /// Letztes Teilergebnis (RUN-031). Es bleibt nach Abbruch, Fehler und Ende
  /// abrufbar (RUN-033), ersetzt aber nie das Endergebnis.
  ToolOutput? partial;
  AppException? error;
  DateTime touched = DateTime.now();

  /// `true`, sobald `202` gesendet wurde. Nur befördert zählt gegen das Limit.
  bool promoted = false;

  /// Wird beendet, sobald der Lauf fertig, fehlgeschlagen oder abgebrochen ist.
  final Completer<void> finished = Completer<void>();

  // ignore: cancel_subscriptions
  StreamSubscription<RunEvent>? _subscription;

  /// Nur im Isolate-Modus (ADR-0053): Isolate und Port des Laufs.
  Isolate? _isolate;

  /// Wird beendet, sobald der Isolate wirklich weg ist (`onExit`, RUN-035).
  /// Nur im Isolate-Modus; sonst nie. Für Tests und Überwachung.
  final Completer<void> exited = Completer<void>();

  /// Beendet den Isolate hart, auch in einer Endlosschleife. Gefahrlos
  /// mehrfach und nach dem regulären Ende; der Port schließt erst bei `onExit`.
  void _release() => _isolate?.kill(priority: Isolate.immediate);
}

/// Alle Läufe einer Server-Instanz. Kein globaler Zustand: Zwei Server im
/// selben Prozess (z. B. in Tests) teilen sich keine Jobs.
final class JobRegistry {
  JobRegistry(this._config, {this.assets, this.catalog = productCatalog});

  final ServerConfig _config;
  final AssetSource? assets;

  /// Tool-Liste, die der Isolate neu aufbaut (Top-Level-Funktion, sendbar).
  /// Nur Tests tauschen sie aus (ADR-0053).
  final CatalogLoader catalog;
  final Map<String, Job> _jobs = {};
  final Random _random = Random.secure(); // nicht vorhersagbare IDs

  Job? operator [](String id) => _jobs[id];

  /// Startet [entry] mit [values]. Der Lauf läuft sofort; ob er ein Job wird,
  /// entscheidet [promote].
  Job start(ToolEntry entry, Map<String, Object?> values) {
    _prune();
    late final Job job;
    final ctx = RunContext(
      assets: assets,
      catalogs: catalogs,
      onEvent: (event) => _apply(job, event),
    );
    job = Job(_newId(), entry, ctx);
    _jobs[job.id] = job;
    if (_config.useIsolate) {
      unawaited(_spawn(job, entry, values));
    } else {
      job._subscription = entry
          .runValues(values, ctx)
          .listen(
            (event) => _apply(job, event),
            onError: (Object error) =>
                _fail(job, const AppException('error_internal')),
            // Ein Strom ohne Ereignis endet nach Abbruch (RUN-015) oder, wenn
            // das Tool nichts lieferte, als interner Fehler.
            onDone: () {
              if (job.state == JobState.running) {
                _fail(job, const AppException('error_internal'));
              }
            },
            cancelOnError: true,
          );
    }
    // Zeitlimit (RUN-019): Tool-Limit, höchstens `jobTimeout` (JOB-024).
    final limit = entry.timeLimit < _config.jobTimeout
        ? entry.timeLimit
        : _config.jobTimeout;
    Timer(limit, () {
      if (job.state == JobState.running) {
        job.ctx.cancel();
        unawaited(job._subscription?.cancel());
        _fail(job, AppException.limit(kind: LimitKind.time));
      }
    });
    return job;
  }

  /// Befördert einen noch laufenden Lauf zum Job. `false`, wenn schon zu viele
  /// Jobs laufen; der Lauf wird dann abgebrochen (HTTP 429).
  bool promote(Job job) {
    final running = _jobs.values.where(
      (j) => j.promoted && j.state == JobState.running,
    );
    if (running.length >= _config.maxConcurrentJobs) {
      unawaited(cancel(job));
      _jobs.remove(job.id);
      return false;
    }
    job.promoted = true;
    return true;
  }

  /// Vergisst einen Lauf, der innerhalb der Wartezeit endete.
  void discard(Job job) => _jobs.remove(job.id);

  /// Bricht einen laufenden Job ab; `false`, wenn er nicht mehr läuft.
  Future<bool> cancel(Job job) async {
    if (job.state != JobState.running) return false;
    job.ctx.cancel(); // das Tool hält an der nächsten `checkpoint()`-Stelle
    job.state = JobState.cancelled;
    _complete(job);
    await job._subscription?.cancel();
    return true;
  }

  /// Startet den Lauf in einem eigenen Isolate (RUN-034). Alles, was von dort
  /// kommt, läuft durch [_apply]; ein Isolate ohne Endereignis oder mit
  /// unbehandeltem Fehler ist ein interner Fehler.
  Future<void> _spawn(
    Job job,
    ToolEntry entry,
    Map<String, Object?> values,
  ) async {
    final port = ReceivePort();
    port.listen((Object? message) {
      if (message is RunEvent) {
        _apply(job, message);
        return;
      }
      // `null` = onExit, `List` = onError (nie ins JSON, ERR-013). Ein Ende
      // ohne Endereignis ist ein interner Fehler (greift nur, wenn der Lauf
      // noch `running` ist).
      _fail(
        job,
        const AppException('error_internal', kind: ErrorKind.internal),
      );
      if (message == null) {
        port.close(); // nach `onExit` kommt nichts mehr
        job._isolate = null;
        if (!job.exited.isCompleted) job.exited.complete();
      }
    });
    try {
      final isolate = await spawnToolRun(
        port: port.sendPort,
        catalog: catalog,
        toolId: entry.id,
        values: values,
        assetRoot: _config.assetRoot,
      );
      job._isolate = isolate;
      // Abbruch oder Limit kamen schon vor dem Start des Isolates an.
      if (job.state != JobState.running) job._release();
    } on Object {
      port.close();
      _fail(
        job,
        const AppException('error_internal', kind: ErrorKind.internal),
      );
    }
  }

  void _apply(Job job, RunEvent event) {
    if (job.state != JobState.running) return;
    job.touched = DateTime.now();
    switch (event) {
      case RunProgress(:final done, :final total):
        job
          ..done = done
          ..total = total;
      case RunPartial(:final output):
        job.partial = output; // nur das letzte Teilergebnis
      case RunDone(:final output):
        job
          ..output = output
          ..state = JobState.done;
        _complete(job);
      case RunError(:final error):
        _fail(job, error);
    }
  }

  void _fail(Job job, AppException error) {
    if (job.state != JobState.running) return;
    job
      ..error = error
      ..state = JobState.failed;
    _complete(job);
  }

  void _complete(Job job) {
    job._release(); // Isolate beenden: Ende, Fehler, Limit und Abbruch
    if (!job.finished.isCompleted) job.finished.complete();
  }

  /// Entfernt beendete Jobs nach der TTL, damit der Speicher nicht wächst.
  void _prune() {
    final now = DateTime.now();
    _jobs.removeWhere(
      (_, job) =>
          job.state != JobState.running &&
          now.difference(job.touched) > _config.jobTtl,
    );
  }

  String _newId() => base64Url
      .encode(List<int>.generate(12, (_) => _random.nextInt(256)))
      .replaceAll('=', '');
}
