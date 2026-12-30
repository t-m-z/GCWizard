/// Kartenadapter (ADR-0013, COMP-006/007): Vertrag zwischen `GcwMap` und dem
/// Kartenpaket. Er kennt nur Koordinaten und Widgets; welches Paket die
/// Kacheln zeichnet, steht allein in der Umsetzung. Im Test ersetzt ihn eine
/// Fläche ohne Netz (COMP-009).
library;

import 'package:flutter/widgets.dart';
import 'package:gcw_core/gcw_core.dart';

/// Neue Stelle eines Markers beim Ziehen; [done], wenn er losgelassen ist.
typedef MarkerMove = void Function(Coordinate coordinate, {required bool done});

/// Ein Widget an einer Stelle der Karte. Die Mitte seiner Unterkante zeigt auf
/// die Koordinate, mit [centered] seine Mitte.
final class MapMarker {
  final Coordinate coordinate;
  final Size size;
  final Widget child;
  final bool centered;

  /// Lässt den Marker verschieben. Er braucht dann einen [key], der ihn auch
  /// an neuer Stelle erkennt.
  final MarkerMove? onMove;
  final Key? key;
  const MapMarker({
    required this.coordinate,
    required this.size,
    required this.child,
    this.centered = false,
    this.onMove,
    this.key,
  });
}

final class MapPath {
  final List<Coordinate> points;
  final Color color;
  final VoidCallback? onTap;
  const MapPath(this.points, {required this.color, this.onTap});
}

/// Knöpfe außerhalb der Karte steuern sie hierüber. Die Umsetzung trägt sich
/// beim Aufbau ein; davor geschieht nichts.
final class MapSurfaceController {
  VoidCallback? zoomIn;
  VoidCallback? zoomOut;

  /// Zeigt alle Marker und Linien.
  VoidCallback? fit;

  /// Mitte des Ausschnitts.
  Coordinate Function()? center;

  /// Rückt eine Stelle in die Mitte.
  ValueChanged<Coordinate>? moveTo;
}

abstract interface class MapSurface {
  Widget build({
    required List<MapMarker> markers,
    required List<MapPath> paths,
    required MapSurfaceController controller,
    ValueChanged<Coordinate>? onTap,

    /// Langes Drücken oder die rechte Maustaste.
    ValueChanged<Coordinate>? onLongPress,
  });
}
