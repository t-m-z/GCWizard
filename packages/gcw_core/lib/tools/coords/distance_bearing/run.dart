/// Distanz und Peilung: kürzeste Entfernung (Geodäte) oder gleichbleibender Kurs
/// (Loxodrome) und Richtungen auf WGS84.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/output.dart';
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
    final ellipsoid = model.a.ellipsoid;
    final result = model.course.distanceBearingOf(a, b, ellipsoid);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'distance_bearing.distance',
          output: lengthOutput(result.distance, model.unit, ctx),
        ),
        (
          labelKey: 'distance_bearing.bearing_ab',
          output: fixedOutput(result.bearingAToB, '°'),
        ),
        (
          labelKey: 'distance_bearing.bearing_ba',
          output: fixedOutput(result.bearingBToA, '°'),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(a, 'distance_bearing.a'),
                MapPoint(b, 'distance_bearing.b'),
              ],
              lines: [model.course.line(a, b, ellipsoid)],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(DistanceBearingTool());
