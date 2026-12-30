/// Orte einer Cartridge als Karte für das Werkzeug „Karte“.
library;

import '../../src/coordinate.dart';
import '../map_drawing/drawing_json.dart';
import '../map_drawing/map_drawing.dart';
import 'cartridge.dart';

const _startColor = 0x4CAF50;
const _zoneColor = 0xF44336;
const _otherColor = 0x2196F3;

/// Startpunkt, Zonen, Personen und Gegenstände mit eigenem Ort; mit [only] nur
/// diese Liste. `null`, wenn es dort keinen Ort gibt. Zonen sind als Umriss mit
/// einem Punkt in der Mitte gezeichnet.
String? cartridgeMap(CartridgeContent content, {CartridgeSection? only}) {
  final drawing = MapDrawing();
  final start = content.start;
  if (only == null && start != null) {
    drawing.points.add(
      DrawnPoint(
        _coordinate(start),
        name: _cartridgeName(content),
        color: _startColor,
      ),
    );
  }
  for (final MapEntry(key: section, value: entries)
      in content.sections.entries) {
    if (only != null && only != section) continue;
    for (final entry in entries) {
      final center = entry.center;
      if (center == null) continue;
      drawing.points.add(
        DrawnPoint(
          _coordinate(center),
          name: entry.name.isEmpty ? entry.lua : entry.name,
          color: section == CartridgeSection.zones ? _zoneColor : _otherColor,
        ),
      );
      final corners = [
        for (final point in entry.points)
          DrawnPoint(_coordinate(point), visible: false, color: _zoneColor),
      ];
      if (corners.length < 2) continue;
      drawing.points.addAll(corners);
      drawing.lines.add(
        DrawnLine([...corners, corners.first], color: _zoneColor),
      );
    }
  }
  return drawing.isEmpty ? null : writeDrawing(drawing);
}

String _cartridgeName(CartridgeContent content) =>
    content.rows
        .where((row) => row.name == 'name')
        .map((row) => row.value)
        .firstOrNull ??
    '';

Coordinate _coordinate(CartridgePoint point) =>
    Coordinate(point.latitude, point.longitude);
