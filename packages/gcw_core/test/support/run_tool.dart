// Test-Helfer für Logiktests (TEST-006): ein Tool per ID mit Rohwerten
// ausführen – genau wie App und Server (`ToolEntry.runValues`).
//
// Warum über die Registry statt direkt `MyTool().run(model)`? So prüft jeder
// Test auch die Feldbeschreibung und die zentrale Prüfung mit. Ein Tippfehler
// im Feldnamen fällt sofort auf (`error_field_unknown`).
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:test/test.dart';

/// Die echten Dateien des Kerns, relativ zum Paketordner.
final AssetSource libAssets = _LibAssets();

final class _LibAssets implements AssetSource {
  @override
  Future<String> loadString(String path) => File(path).readAsString();

  @override
  Future<Uint8List> loadBytes(String path) => File(path).readAsBytes();
}

/// Führt das Tool aus und liefert das letzte Ereignis.
Future<RunEvent> runTool(
  String id,
  Map<String, Object?> values, {
  AssetSource? assets,
}) async {
  final entry = toolEntries.firstWhere((e) => e.id == id);
  final events = await entry
      .runValues(values, RunContext(catalogs: catalogs, assets: assets))
      .toList();
  return events.last;
}

/// Erwartet Erfolg und liefert die Ausgabe.
Future<ToolOutput> runOk(
  String id,
  Map<String, Object?> values, {
  AssetSource? assets,
}) async {
  final event = await runTool(id, values, assets: assets);
  expect(
    event,
    isA<RunDone>(),
    reason: event is RunError ? '$id: ${event.error.code}' : '$event',
  );
  return (event as RunDone).output;
}

/// Erwartet einen erwarteten Fehler und liefert ihn.
Future<AppException> runErr(
  String id,
  Map<String, Object?> values, {
  AssetSource? assets,
}) async {
  final event = await runTool(id, values, assets: assets);
  expect(event, isA<RunError>(), reason: '$event');
  return (event as RunError).error;
}
