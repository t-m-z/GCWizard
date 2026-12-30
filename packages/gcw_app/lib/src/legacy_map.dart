/// Karten der alten App.
library;

import 'dart:convert';
import 'dart:math';

import 'package:gcw_core/gcw_core.dart';

import 'legacy_records.dart';
import 'tool_data.dart';

/// Die alte App konnte mehrere Karten speichern; heute gibt es eine.
Future<int> importLegacyMap(KeyValueStore storage, Object? value) async {
  final data = ToolDataStore(storage, 'coords_openmap');
  final stored = await data.read();
  final drawing = stored == null ? MapDrawing() : readDrawing(stored);
  if (drawing == null) throw const FormatException('coords_openmap');
  final before = drawing.points.length;
  final unchanged = writeDrawing(drawing);
  for (final record in legacyRecords(value)) {
    if (readDrawing(record) case final old?) drawing.addAll(old);
  }
  if (before > 0) drawing.mergeEqual();
  final written = writeDrawing(drawing);
  if (written != unchanged) await data.write(jsonDecode(written) as Object);
  return max(0, drawing.points.length - before);
}
