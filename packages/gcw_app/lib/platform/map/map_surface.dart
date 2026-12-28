/// Kartenadapter (ADR-0013, COMP-006/007): Vertrag zwischen `GcwMap` und dem
/// Kartenpaket. Er kennt nur Koordinaten und Widgets; welches Paket die
/// Kacheln zeichnet, steht allein in der Umsetzung. Im Test ersetzt ihn eine
/// Fläche ohne Netz (COMP-009).
library;

import 'package:flutter/widgets.dart';
import 'package:gcw_core/gcw_core.dart';

/// Ein Widget an einer Stelle der Karte. Die Mitte seiner Unterkante zeigt auf
/// die Koordinate.
final class MapMarker {
  final Coordinate coordinate;
  final Size size;
  final Widget child;
  const MapMarker({
    required this.coordinate,
    required this.size,
    required this.child,
  });
}

/// Knöpfe außerhalb der Karte steuern sie hierüber. Die Umsetzung trägt sich
/// beim Aufbau ein; davor geschieht nichts.
final class MapSurfaceController {
  VoidCallback? zoomIn;
  VoidCallback? zoomOut;

  /// Zeigt alle Marker und Linien.
  VoidCallback? fit;
}

abstract interface class MapSurface {
  Widget build({
    required List<MapMarker> markers,
    required List<List<Coordinate>> lines,
    required Color lineColor,
    required MapSurfaceController controller,
  });
}
