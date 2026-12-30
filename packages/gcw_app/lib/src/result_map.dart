/// Die Karte eines Ergebnisses im Werkzeug „Karte“ weiterbearbeiten.
library;

import 'dart:ui';

import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';
import 'ui_kit/gcw_map.dart';

const _mapTool = 'coords_openmap';

/// Öffnet [scene] als eigene Karte. `null`, wenn [definition] das Werkzeug
/// nicht öffnen darf (NAV-023, TOOL-051).
OpenToolAction? keepMapAction(
  ToolDefinition definition,
  MapScene scene, {
  required String locale,
  required Ellipsoid ellipsoid,
}) {
  if (!definition.opensTools.contains(_mapTool)) return null;
  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
  final drawing = drawingOfScene(
    scene,
    nameOf: (point) => mapPointName(locale, point),
    colorOf: (point) => rgb(mapPointColor(point)),
    lineColor: rgb(GcwMapColors.line),
    ellipsoid: ellipsoid,
  );
  return OpenToolAction(_mapTool, {'content': writeDrawing(drawing)});
}
