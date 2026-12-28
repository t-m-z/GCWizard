/// Konfiguration des Servers (BUILD-012, JOB-024, ADR-0010).
///
/// Alles, was ein Betreiber ändern will, steht hier – nicht verstreut als
/// globale Konstanten. Tests bauen eine eigene Konfiguration (z. B. mit kurzen
/// Zeitlimits), ohne Umgebungsvariablen zu setzen.
library;

import 'dart:io';

final class ServerConfig {
  /// Wurzel von `gcw_core`; Asset-Pfade sind relativ dazu. Variable `GCW_ASSET_ROOT`.
  final String assetRoot;

  /// Höchstens so viele Jobs gleichzeitig; der nächste bekommt 429.
  final int maxConcurrentJobs;

  /// Wie lange ein beendeter Job abrufbar bleibt.
  final Duration jobTtl;

  /// So lange wartet `POST /tools/<id>` auf das Ende des Laufs, bevor er als
  /// Job weiterläuft und `202` antwortet (RUN-028, A-28). Variable
  /// `GCW_RUN_SYNC_MS`, Standard 500 ms.
  final Duration runSyncWait;

  /// Obergrenze der Laufzeit (`failed` + `limit`). Wirksam ist das kleinere von
  /// `ToolEntry.timeLimit` (Standard 30 s, RUN-019) und diesem Wert.
  final Duration jobTimeout;

  /// Größter erlaubter Anfrage-Body in Bytes (BUILD-029). Dateien reisen als
  /// Base64 im JSON, also ca. ein Drittel größer als die Datei; größere
  /// Bodies beantwortet der Server mit 413, bevor er sie ganz liest. Variable
  /// `GCW_MAX_BODY_BYTES`, Standard 2 MiB.
  final int maxBodyBytes;

  /// Tool-Läufe in einem eigenen Isolate ausführen (ADR-0053, BUILD-031).
  /// Variable `GCW_ISOLATE` (`0`/`false`/`off` = aus), Standard an. Aus: Läufe
  /// im Server-Isolate, Abbruch nur kooperativ (RUN-009), wie im Web.
  final bool useIsolate;

  /// Adresse, an die der Server bindet. Standard nur lokal (BUILD-014:
  /// nicht öffentlich betreiben).
  final String host;

  /// Protokollstufe (`info`, `warn`, `error`); im Prototyp ohne Wirkung.
  final String logLevel;

  const ServerConfig({
    this.host = '127.0.0.1',
    this.logLevel = 'info',
    this.assetRoot = 'packages/gcw_core',
    this.maxConcurrentJobs = 2,
    this.jobTtl = const Duration(minutes: 10),
    this.runSyncWait = const Duration(milliseconds: 500),
    this.jobTimeout = const Duration(minutes: 10), // JOB-026: 600000 ms
    this.maxBodyBytes = 2097152,
    this.useIsolate = true,
  });

  /// Liest die Werte aus Umgebungsvariablen; fehlende behalten den Standard.
  /// `factory`-Konstruktor: Er darf rechnen, bevor er ein Objekt zurückgibt.
  ///
  /// Variablen nach BUILD-013: `HOST`, `PORT` (in `bin/server.dart`),
  /// `GCW_RUN_SYNC_MS` (RUN-028), `GCW_ASSET_ROOT`, `GCW_JOB_MAX`,
  /// `GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS` (JOB-026), `GCW_ISOLATE` (BUILD-031).
  /// `GCW_LOG_LEVEL` wird gelesen, der Prototyp protokolliert aber nichts.
  factory ServerConfig.fromEnvironment([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    const defaults = ServerConfig();
    final syncWait = int.tryParse(env['GCW_RUN_SYNC_MS'] ?? '');
    final jobTtl = int.tryParse(env['GCW_JOB_TTL_MS'] ?? '');
    final jobTimeout = int.tryParse(env['GCW_JOB_TIMEOUT_MS'] ?? '');
    return ServerConfig(
      host: env['HOST'] ?? defaults.host,
      assetRoot: env['GCW_ASSET_ROOT'] ?? defaults.assetRoot,
      maxConcurrentJobs:
          int.tryParse(env['GCW_JOB_MAX'] ?? '') ?? defaults.maxConcurrentJobs,
      runSyncWait: syncWait == null
          ? defaults.runSyncWait
          : Duration(milliseconds: syncWait),
      logLevel: env['GCW_LOG_LEVEL'] ?? defaults.logLevel,
      jobTtl: jobTtl == null ? defaults.jobTtl : Duration(milliseconds: jobTtl),
      jobTimeout: jobTimeout == null
          ? defaults.jobTimeout
          : Duration(milliseconds: jobTimeout),
      maxBodyBytes:
          int.tryParse(env['GCW_MAX_BODY_BYTES'] ?? '') ??
          defaults.maxBodyBytes,
      useIsolate: !const [
        '0',
        'false',
        'off',
      ].contains((env['GCW_ISOLATE'] ?? '').toLowerCase()),
    );
  }
}
