/// GUI-loser REST-Server (P2, ADR-0010, ADR-0030, ADR-0034).
///
/// Warum gibt es ihn?
/// - Er belegt P2: dieselbe Tool-Logik läuft ohne Flutter und liefert JSON.
/// - Er belegt ADR-0030: nur `exposed`-Tools sind erreichbar; `omitted` → 404.
/// - Er belegt ADR-0044: jedes Tool hat denselben Lauf-Vertrag; dauert ein
///   Lauf länger als die Wartezeit, wird er zum Job (202 + Status + Abbruch).
///
/// Aufbau – eine Datei je Aufgabe:
///
/// | Datei              | Aufgabe                                       |
/// |--------------------|-----------------------------------------------|
/// | `server.dart`      | Port binden, Route wählen (diese Datei)       |
/// | `src/config.dart`  | Ports, Limits, Asset-Ordner                   |
/// | `src/jobs.dart`    | lange Tools im Hintergrund                    |
/// | `src/isolate_run.dart` | Tool-Lauf im eigenen Isolate (ADR-0053)   |
/// | `src/json.dart`    | Ausgabe/Fehler → JSON und HTTP-Status         |
/// | `src/openapi.dart` | Schnittstellenbeschreibung aus den Definitionen |
///
/// Der Server hat **keine Tool-spezifische Zeile**: Er kennt Tools nur über
/// `toolEntries` und ruft immer `ToolEntry.runValues` auf – wie die App.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

import 'file_asset_source.dart';
import 'src/config.dart';
import 'src/isolate_run.dart';
import 'src/jobs.dart';
import 'src/json.dart';
import 'src/openapi.dart';

export 'src/config.dart' show ServerConfig;
export 'src/isolate_run.dart' show CatalogLoader, productCatalog;

/// Startet den Server. `port: 0` lässt das Betriebssystem einen freien Port
/// wählen (praktisch für Tests). [catalog] wie bei [GcwApi].
Future<HttpServer> startServer({
  int port = 8080,
  ServerConfig config = const ServerConfig(),
  CatalogLoader catalog = productCatalog,
}) async {
  final server = await HttpServer.bind(config.host, port);
  final api = GcwApi(config, catalog: catalog);
  // `listen` verarbeitet jede Anfrage asynchron; ein langer Job blockiert nicht.
  server.listen(api.handle);
  return server;
}

/// Die REST-Schnittstelle. Eine Instanz je Server, kein globaler Zustand.
final class GcwApi {
  /// [catalog] ist die Tool-Liste (Standard: alle registrierten Tools). Nur
  /// Tests geben eine andere Top-Level-Funktion an (ADR-0053).
  GcwApi(this._config, {CatalogLoader catalog = productCatalog})
    : _assets = FileAssetSource(_config.assetRoot),
      _entries = catalog() {
    _jobs = JobRegistry(_config, assets: _assets, catalog: catalog);
  }

  final List<ToolEntry> _entries;

  final ServerConfig _config;
  late final JobRegistry _jobs;
  final AssetSource _assets;

  /// Verteilt eine Anfrage auf die Route. Fehler werden hier zentral zu JSON.
  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      // Dart-3-Pattern über (Methode, Pfadsegmente): jede Route eine Zeile.
      switch ((request.method, request.uri.pathSegments)) {
        case ('GET', ['health']):
          writeJson(response, HttpStatus.ok, {'status': 'ok'});
        case ('GET', ['openapi.json']):
          writeJson(response, HttpStatus.ok, openApi(_exposed));
        case ('GET', ['tools']):
          writeJson(response, HttpStatus.ok, {
            'tools': [for (final tool in _exposed) _summary(tool)],
          });
        case ('GET', ['tools', final id]):
          writeJson(response, HttpStatus.ok, _summary(_find(id).definition));
        case ('POST', ['tools', final id]):
          await _run(request, _find(id));
        case ('GET', ['jobs', final id]):
          writeJson(response, HttpStatus.ok, jobJson(_job(id)));
        case ('DELETE', ['jobs', final id]):
          final job = _job(id);
          if (await _jobs.cancel(job)) {
            writeJson(response, HttpStatus.ok, jobJson(job));
          } else {
            writeProblem(response, HttpStatus.conflict, 'not_running', id);
          }
        default:
          writeProblem(
            response,
            HttpStatus.notFound,
            'not_found',
            request.uri.path,
          );
      }
    } on _ApiProblem catch (p) {
      writeProblem(response, p.status, p.code, p.detail);
    } on Object {
      // Bewusst breit (Grenze zum Netz): Kein Fehler darf den Prozess beenden
      // oder Interna verraten – 500 ohne Stacktrace (ERR-013).
      writeJson(response, HttpStatus.internalServerError, {
        'type': 'about:blank',
        'title': 'error_internal',
        'code': 'error_internal',
      });
    }
  }

  Iterable<ToolDefinition> get _exposed => _entries
      .map((e) => e.definition)
      .where((d) => d.server == ServerExposure.exposed);

  Map<String, Object?> _summary(ToolDefinition tool) => {
    'id': tool.id,
    'titleKey': tool.titleKey,
    'category': tool.category,
    'codec': tool.codec,
    'runMode': tool.runMode.name,
  };

  /// Sucht ein exponiertes Tool; sonst 404 (auch für `omitted`, ADR-0030).
  ToolEntry _find(String id) {
    for (final entry in _entries) {
      if (entry.id == id && entry.definition.server == ServerExposure.exposed) {
        return entry;
      }
    }
    throw _ApiProblem(HttpStatus.notFound, 'unknown_tool', id);
  }

  Job _job(String id) =>
      _jobs[id] ?? (throw _ApiProblem(HttpStatus.notFound, 'unknown_job', id));

  /// Ein Lauf für jedes Tool (RUN-028): Endet er innerhalb von
  /// `runSyncWait`, kommt `200` (oder der Fehler); sonst läuft er als Job
  /// weiter und die Antwort ist `202` mit `id` und `statusUrl`. Der Tool-Autor
  /// deklariert dafür nichts.
  Future<void> _run(HttpRequest request, ToolEntry entry) async {
    final values = await _readBody(request);
    final job = _jobs.start(entry, values);
    try {
      await job.finished.future.timeout(_config.runSyncWait);
    } on TimeoutException {
      // läuft noch: wird zum Job
    }
    switch (job.state) {
      case JobState.done:
        _jobs.discard(job);
        writeJson(request.response, HttpStatus.ok, outputJson(job.output!));
      case JobState.failed:
        _jobs.discard(job);
        final error = job.error!;
        writeJson(request.response, statusFor(error), problemJson(error));
      case JobState.cancelled:
        _jobs.discard(job);
        writeProblem(
          request.response,
          HttpStatus.conflict,
          'cancelled',
          entry.id,
        );
      case JobState.running:
        if (!_jobs.promote(job)) {
          request.response.headers.set('Retry-After', '5');
          throw _ApiProblem(
            HttpStatus.tooManyRequests,
            'too_many_jobs',
            entry.id,
          );
        }
        writeJson(request.response, HttpStatus.accepted, {
          ...jobJson(job),
          'statusUrl': '/jobs/${job.id}',
        });
    }
  }

  /// Liest den JSON-Body als Werte-Map; ein leerer Body ist `{}`.
  /// Die Feldprüfung macht der Kern (422), hier nur „ist es ein JSON-Objekt?“ (400).
  Future<Map<String, Object?>> _readBody(HttpRequest request) async {
    // Gelesen wird mit Grenze (BUILD-029): Ein zu großer Body endet mit 413,
    // ohne dass der Server ihn ganz in den Speicher holt.
    // Der Rest wird weiter gelesen, aber verworfen: Brächen wir das Lesen ab,
    // schlösse Dart die Verbindung, bevor der Client die 413-Antwort sieht.
    final bytes = BytesBuilder(copy: false);
    var total = 0;
    var tooLarge = false;
    await for (final chunk in request) {
      total += chunk.length;
      if (tooLarge || total > _config.maxBodyBytes) {
        tooLarge = true;
        bytes.clear(); // Speicher bleibt begrenzt
      } else {
        bytes.add(chunk);
      }
    }
    if (tooLarge) {
      throw const _ApiProblem(
        HttpStatus.requestEntityTooLarge,
        'payload_too_large',
        'body',
      );
    }
    try {
      final raw = utf8.decode(bytes.takeBytes());
      if (raw.trim().isEmpty) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      // fällt durch zu 400
    }
    throw const _ApiProblem(HttpStatus.badRequest, 'invalid_json', 'body');
  }
}

/// Protokollfehler mit HTTP-Status; `handle` macht daraus problem+json.
final class _ApiProblem implements Exception {
  final int status;
  final String code;
  final String detail;
  const _ApiProblem(this.status, this.code, this.detail);
}
