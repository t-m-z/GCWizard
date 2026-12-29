/// Karte als Daten (ADR-0013, COMP-006): Punkte und Linien ohne Kacheln, Zoom
/// oder Farben. Die App zeichnet sie über einen Kartenadapter; Tests und
/// Server kommen ohne Karte aus.
library;

import 'coordinate.dart';

/// Rolle eines Punkts: eingegeben oder berechnet. Die Farbe wählt die App.
enum MapPointRole { input, result }

final class MapPoint {
  final Coordinate coordinate;

  /// Beschriftung als Textschlüssel.
  final String labelKey;
  final MapPointRole role;

  /// Zählt gleichartige Punkte: Die Zahl steht hinter der Beschriftung.
  final int? number;
  const MapPoint(
    this.coordinate,
    this.labelKey, {
    this.role = MapPointRole.input,
    this.number,
  });
}

/// Eine Linie als Folge von Punkten. Eine Geodäte ist auf der Karte krumm; das
/// Tool liefert deshalb genug Zwischenpunkte.
final class MapLine {
  final List<Coordinate> path;
  const MapLine(this.path);
}

final class MapScene {
  final List<MapPoint> points;
  final List<MapLine> lines;
  const MapScene({required this.points, this.lines = const []});
}
