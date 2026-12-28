import 'package:flutter/widgets.dart';
import 'package:gcw_app/platform/map/map_surface.dart';
import 'package:gcw_core/gcw_core.dart';

/// Karte ohne Netz und Kacheln (COMP-009): zeigt nur die Marker und merkt sich,
/// was sie zeichnen sollte.
final class FakeMapSurface implements MapSurface {
  const FakeMapSurface({this.onBuild, this.onCommand});

  final void Function(List<MapMarker> markers, List<List<Coordinate>> lines)?
  onBuild;
  final void Function(String command)? onCommand;

  @override
  Widget build({
    required List<MapMarker> markers,
    required List<List<Coordinate>> lines,
    required Color lineColor,
    required MapSurfaceController controller,
  }) {
    onBuild?.call(markers, lines);
    controller
      ..zoomIn = (() => onCommand?.call('in'))
      ..zoomOut = (() => onCommand?.call('out'))
      ..fit = (() => onCommand?.call('fit'));
    return Wrap(
      children: [
        for (final marker in markers)
          SizedBox.fromSize(size: marker.size, child: marker.child),
      ],
    );
  }
}
