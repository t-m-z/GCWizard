/// Gemeinsame Teile der Ergebnisse von Koordinaten-Tools.
library;

import '../../src/map_scene.dart';
import '../../src/output.dart';
import '../../src/run_contract.dart';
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
  final unit = ctx.catalogs.unitCategories
      .firstWhere((c) => c.key == 'length')
      .unitByKey(unitKey);
  return fixedOutput(meters / unit.factor, ' ${unit.symbol}');
}

/// Kreis auf dem Ellipsoid als geschlossene Linie für die Karte.
MapLine circleLine(Coordinate center, double radius, Ellipsoid ellipsoid) =>
    MapLine([
      for (var bearing = 0; bearing <= 360; bearing += 4)
        projection(center, bearing.toDouble(), radius, ellipsoid),
    ]);
