/// Distanz und Peilung: kürzeste Entfernung (Geodäte) oder gleichbleibender Kurs
/// (Loxodrome) und Richtungen auf WGS84.
library;

import '../../../domain/coordinates/fixed_number.dart';
import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DistanceBearingTool extends CalcTool<DistanceBearingModel> {
  const DistanceBearingTool();

  @override
  ToolDefinition get definition => distanceBearingDefinition;

  @override
  DistanceBearingModel create(FieldValues values) => DistanceBearingModel(
    Course.values.byName(values.member),
    values.coordinate('a'),
    values.coordinate('b'),
    values.unit('unit'),
  );

  @override
  Result<ToolOutput> run(DistanceBearingModel model, RunContext ctx) {
    final Coordinate a, b;
    switch (model.a.read()) {
      case Ok(:final value):
        a = value;
      case Err(:final error):
        return Err(error);
    }
    switch (model.b.read()) {
      case Ok(:final value):
        b = value;
      case Err(:final error):
        return Err(error);
    }
    final unit = ctx.catalogs.unitCategories
        .firstWhere((c) => c.key == 'length')
        .unitByKey(model.unit);
    final result = model.course.distanceBearingOf(a, b, Ellipsoid.wgs84);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'distance_bearing.distance',
          output: _number(result.distance / unit.factor, ' ${unit.symbol}'),
        ),
        (
          labelKey: 'distance_bearing.bearing_ab',
          output: _number(result.bearingAToB, '°'),
        ),
        (
          labelKey: 'distance_bearing.bearing_ba',
          output: _number(result.bearingBToA, '°'),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(a, 'distance_bearing.a'),
                MapPoint(b, 'distance_bearing.b'),
              ],
              lines: [model.course.line(a, b, Ellipsoid.wgs84)],
            ),
          ),
        ),
      ]),
    );
  }

  /// Wie in der alten App: acht Stellen zum Kopieren, vier mit Einheit in der
  /// Anzeige.
  TextOutput _number(double value, String symbol) => TextOutput(
    formatFixed(value, integers: 1, min: 1, max: 8),
    display: '${formatFixed(value, integers: 1, min: 1, max: 4)}$symbol',
  );
}

ToolEntry createEntry() => const ToolEntry(DistanceBearingTool());
