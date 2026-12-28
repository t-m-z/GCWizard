/// Tool-Lauf in einem eigenen Isolate (ADR-0053, RUN-034/035, BUILD-031).
///
/// Warum? Synchroner Dart-Code ist im selben Isolate nicht unterbrechbar
/// (RUN-009): Ein Tool ohne `checkpoint()` hielte den Event-Loop des Servers
/// an, kein Zeitlimit und kein `DELETE` käme durch. Ein eigener Isolate hat
/// einen eigenen Event-Loop und kann von außen **beendet** werden
/// (`Isolate.kill`). Das Tool merkt davon nichts: Es sieht denselben
/// `RunContext`, der Server bekommt dieselben `RunEvent`s.
///
/// Was über die Isolate-Grenze geht (alles sendbar, nichts mit Closures):
///
/// | Richtung        | Inhalt                                                    |
/// |-----------------|-----------------------------------------------------------|
/// | hin (Start)     | `SendPort`, Katalog-Funktion, Tool-ID, Eingabewerte (JSON/`Uint8List`), Asset-Wurzel |
/// | zurück          | `RunProgress`, `RunPartial`, am Ende `RunDone` oder `RunError` |
/// | Ende            | `Isolate.exit(port, ereignis)`: letzte Nachricht und Ende in einem Schritt |
///
/// Der Katalog wird **im Isolate** über eine Top-Level-Funktion neu gebaut
/// (`CatalogLoader`), statt `ToolEntry` zu senden: Tools sind `const`-Objekte
/// im Programm, ein Isolate derselben Programmgruppe findet sie ohne Kopie.
/// `RunError.cause`/`stack` werden nicht gesendet (nie im JSON, ERR-013).
library;

import 'dart:isolate';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';

import '../file_asset_source.dart';

/// Liefert die Tool-Liste. **Muss eine Top-Level- oder statische Funktion
/// sein**, damit sie in den Isolate gesendet werden kann.
typedef CatalogLoader = List<ToolEntry> Function();

/// Produktkatalog: alle registrierten Tools.
List<ToolEntry> productCatalog() => toolEntries;

/// Startet den Lauf von [toolId] in einem neuen Isolate. Ereignisse, ein
/// `null` (Isolate ohne Endereignis beendet) und `List` (unbehandelter
/// Fehler) kommen auf [port]; der Aufrufer schließt den Port.
Future<Isolate> spawnToolRun({
  required SendPort port,
  required CatalogLoader catalog,
  required String toolId,
  required Map<String, Object?> values,
  required String assetRoot,
}) => Isolate.spawn<List<Object?>>(
  _toolMain,
  [port, catalog, toolId, values, assetRoot],
  onExit: port,
  onError: port,
  errorsAreFatal: true,
);

const _internal = AppException('error_internal', kind: ErrorKind.internal);

Future<void> _toolMain(List<Object?> message) async {
  final port = message[0]! as SendPort;
  final catalog = message[1]! as CatalogLoader;
  final toolId = message[2]! as String;
  final values = (message[3]! as Map).cast<String, Object?>();
  final assetRoot = message[4]! as String;
  RunEvent end = const RunError(_internal);
  try {
    final entry = catalog().firstWhere((e) => e.id == toolId);
    final ctx = RunContext(
      assets: FileAssetSource(assetRoot),
      catalogs: catalogs,
      onEvent: port.send,
    );
    await for (final event in entry.runValues(values, ctx)) {
      switch (event) {
        case RunDone():
          end = event;
        case RunError(:final error):
          end = RunError(error); // ohne cause/stack
        case RunProgress() || RunPartial():
          port.send(event);
      }
      if (event is RunDone || event is RunError) break; // genau ein Ende
    }
  } on Object {
    end = const RunError(_internal);
  }
  Isolate.exit(port, end);
}
