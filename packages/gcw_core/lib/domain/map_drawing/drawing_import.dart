/// Karten aus Text und Dateien lesen, das Format wird erkannt.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../src/coords.dart';
import '../../src/files.dart';
import '../files/file_type.dart';
import 'drawing_json.dart';
import 'gpx_kml.dart';
import 'map_drawing.dart';

export 'drawing_json.dart' show readDrawing, writeDrawing, writeGeoJson;
export 'gpx_kml.dart' show writeGpx, writeKml;
export 'map_drawing.dart';

/// Endungen, die [readDrawingFile] liest.
const drawingExtensions = ['gpx', 'kml', 'kmz', 'json', 'geojson', 'zip'];

/// Größte Datei, gepackt und entpackt.
const _maxBytes = 25 * 1024 * 1024;

/// Karte der alten oder neuen App (JSON, Link oder dessen Inhalt), GeoJSON,
/// GPX oder KML. `null`, wenn [text] nichts davon ist.
MapDrawing? readDrawingText(String text) {
  text = text.trim();
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  if (text.startsWith('<')) return readGpxOrKml(text);
  if (!text.startsWith('{')) {
    final link = RegExp(r'[?&]content=([^&#\s]+)').firstMatch(text)?[1];
    try {
      if (link != null) text = Uri.decodeComponent(link).trim();
      if (!text.startsWith('{')) text = _unpackLink(text);
    } on Object {
      return null; // kein Base64, kein GZip oder kein Text
    }
  }
  try {
    final data = jsonDecode(text);
    return readDrawing(data) ?? readGeoJson(data);
  } on FormatException {
    return null;
  }
}

/// Die alte App packt die Karte für Links: GZip, dann Base64 mit `_-~` statt
/// `/+=`.
String _unpackLink(String text) {
  final bytes = base64.decode(
    base64.normalize(
      text.replaceAll('_', '/').replaceAll('-', '+').replaceAll('~', '='),
    ),
  );
  final files = unpack(bytes, fileTypeOf(bytes), maxBytes: _maxBytes);
  return utf8.decode(files!.single.bytes!);
}

/// Alle Karten aus [file]; aus einem Archiv die aller lesbaren Dateien, in
/// einer Pocket Query zum Beispiel die Caches und ihre Wegpunkte.
MapDrawing? readDrawingFile(FileValue file) {
  if (file.size > _maxBytes) return null;
  final type = fileTypeOf(file.bytes);
  if (type.extension != 'zip') return readDrawingText(_text(file.bytes));
  MapDrawing? all;
  for (final entry
      in unpack(file.bytes, type, maxBytes: _maxBytes) ??
          const <({String name, int size, Uint8List? bytes})>[]) {
    final name = entry.name.toLowerCase();
    if (!drawingExtensions.any((extension) => name.endsWith('.$extension'))) {
      continue;
    }
    if (entry.bytes == null) continue;
    final drawing = readDrawingText(_text(entry.bytes!));
    if (drawing != null) (all ??= MapDrawing()).addAll(drawing);
  }
  return all?..mergeEqual();
}

/// UTF-8, UTF-16 mit Kennung, sonst Latin-1.
String _text(Uint8List bytes) {
  if (bytes.length > 1) {
    final little = bytes[0] == 0xFF && bytes[1] == 0xFE;
    if (little || bytes[0] == 0xFE && bytes[1] == 0xFF) {
      return String.fromCharCodes([
        for (var i = 2; i + 1 < bytes.length; i += 2)
          little ? bytes[i] | bytes[i + 1] << 8 : bytes[i] << 8 | bytes[i + 1],
      ]);
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Eine Koordinate je Zeile. `null`, sobald eine Zeile keine ist.
MapDrawing? readDrawnCoordinates(
  String text,
  List<CoordinateFormatInfo> formats,
) {
  final drawing = MapDrawing();
  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    final found = recognizeCoordinates(formats, line.trim());
    if (found.isEmpty) return null;
    drawing.points.add(
      DrawnPoint(found.first.coordinate, format: found.first.format.key),
    );
  }
  return drawing.isEmpty ? null : drawing;
}
