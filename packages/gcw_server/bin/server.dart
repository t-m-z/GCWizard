/// Einstiegspunkt des Servers.
///
/// Start (Windows/PowerShell, im Ordner `refactoring/arc/prototype`):
///   dart run packages/gcw_server/bin/server.dart
/// Anderer Port:
///   $env:PORT=9090; dart run packages/gcw_server/bin/server.dart
///
/// Warum eine eigene `bin/`-Datei? `dart run` und `dart compile exe` brauchen
/// einen klaren Einstiegspunkt mit `main()`. Die eigentliche Logik liegt in
/// `package:gcw_server/server.dart`, damit Tests sie ohne Prozessstart nutzen.
library;

import 'dart:io';

import 'package:gcw_server/server.dart';

Future<void> main() async {
  // `Platform.environment` liest Umgebungsvariablen; fehlt PORT, nehmen wir 8080.
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;

  final server = await startServer(
    port: port,
    config: ServerConfig.fromEnvironment(),
  );
  stdout.writeln(
    'GCW Prototyp-Server läuft auf http://127.0.0.1:${server.port}',
  );
  stdout.writeln('Beenden mit Strg+C.');
}
