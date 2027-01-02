/// Gemeinsame Teile der Ergebnisse von Koordinaten-Tools.
library;

import '../../src/map_scene.dart';
import '../../src/output.dart';
import '../../src/run_contract.dart';
import '../../src/units.dart';
import 'fixed_number.dart';
import 'geodesy.dart';

/// Wie in der alten App: acht Stellen zum Kopieren, vier mit [symbol] in der
/// Anzeige.
TextOutput fixedOutput(double value, String symbol) => TextOutput(
  formatFixed(value, integers: 1, min: 1, max: 8),
  display: '${formatFixed(value, integers: 1, min: 1, max: 4)}$symbol',
);

/// Eine Länge in Metern, gezeigt in der Einheit mit dem Schlüssel [unitKey].
TextOutput lengthOutput(double meters, String unitKey, RunContext ctx) {
  final unit = lengthUnit(unitKey, ctx);
  return fixedOutput(meters / unit.factor, ' ${unit.symbol}');
}

UnitInfo lengthUnit(String key, RunContext ctx) => ctx.catalogs.unitCategories
    .firstWhere((c) => c.key == 'length')
    .unitByKey(key);

/// Gefundene Punkte und die Karte dazu. Ohne [points] sagt die Überschrift der
/// Karte, dass es keinen Schnittpunkt gibt; man sieht dann, woran es liegt.
SectionsOutput pointsOutput(
  List<Coordinate> points, {
  required String labelKey,
  required List<MapPoint> inputs,
  required List<MapLine> lines,
  ({String labelKey, List<String> values})? details,
}) => SectionsOutput([
  if (points.isNotEmpty)
    (
      labelKey: labelKey,
      output: points.length == 1 && details == null
          ? CoordinateOutput(points.single)
          : CoordinateListOutput(points, details: details),
    ),
  (
    labelKey: points.isEmpty ? 'intersections.none' : 'result.map',
    output: MapOutput(
      MapScene(
        points: [
          ...inputs,
          for (final (i, point) in points.indexed)
            MapPoint(
              point,
              labelKey,
              role: MapPointRole.result,
              number: points.length == 1 ? null : i + 1,
            ),
        ],
        lines: lines,
      ),
    ),
  ),
]);

/// Kreis auf dem Ellipsoid als geschlossene Linie für die Karte.
MapLine circleLine(Coordinate center, double radius, Ellipsoid ellipsoid) =>
    MapLine([
      for (var bearing = 0; bearing <= 360; bearing += 4)
        projection(center, bearing.toDouble(), radius, ellipsoid),
    ]);
