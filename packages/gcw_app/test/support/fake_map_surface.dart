import 'package:flutter/widgets.dart';
import 'package:gcw_app/platform/map/map_surface.dart';
import 'package:gcw_core/gcw_core.dart';

/// Karte ohne Netz und Kacheln (COMP-009): zeigt nur die Marker und merkt sich,
/// was sie zeichnen sollte.
final class FakeMapSurface implements MapSurface {
  const FakeMapSurface({this.onBuild, this.onCommand, this.onGestures});

  final void Function(List<MapMarker> markers, List<List<Coordinate>> lines)?
  onBuild;

  /// Gibt dem Test die Linien und die Gesten der Karte.
  final void Function(
    List<MapPath> paths,
    ValueChanged<Coordinate>? onTap,
    ValueChanged<Coordinate>? onLongPress,
  )?
  onGestures;
  final void Function(String command)? onCommand;

  @override
  Widget build({
    required List<MapMarker> markers,
    required List<MapPath> paths,
    required MapSurfaceController controller,
    ValueChanged<Coordinate>? onTap,
    ValueChanged<Coordinate>? onLongPress,
  }) {
    onBuild?.call(markers, [for (final path in paths) path.points]);
    onGestures?.call(paths, onTap, onLongPress);
    controller
      ..zoomIn = (() => onCommand?.call('in'))
      ..zoomOut = (() => onCommand?.call('out'))
      ..fit = (() => onCommand?.call('fit'))
      ..center = (() => const Coordinate(50, 10))
      ..moveTo = ((_) => onCommand?.call('move'));
    return Wrap(
      children: [
        for (final marker in markers)
          SizedBox.fromSize(size: marker.size, child: marker.child),
      ],
    );
  }
}
