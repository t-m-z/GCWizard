/// Wegpunktprojektion: Zielpunkt aus Start, Peilung und Entfernung (Geodäte oder
/// Loxodrome auf WGS84), auch rückwärts.
library;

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

final class WaypointProjectionTool extends CalcTool<WaypointProjectionModel> {
  const WaypointProjectionTool();

  @override
  ToolDefinition get definition => waypointProjectionDefinition;

  @override
  WaypointProjectionModel create(FieldValues values) => WaypointProjectionModel(
    course: Course.values.byName(values.member),
    start: values.coordinate('start'),
    distance: values.decimal('distance'),
    unit: values.unit('unit'),
    bearing: values.decimal('bearing'),
    reverse: values.flag('reverse'),
  );

  @override
  Future<Result<ToolOutput>> run(
    WaypointProjectionModel model,
    RunContext ctx,
  ) async {
    final Coordinate start;
    switch (model.start.read()) {
      case Ok(:final value):
        start = value;
      case Err(:final error):
        return Err(error);
    }
    if (model.distance < 0) {
      return const Err(
        AppException('error_field_range', fields: {'field': 'distance'}),
      );
    }
    final unit = ctx.catalogs.unitCategories
        .firstWhere((c) => c.key == 'length')
        .unitByKey(model.unit);
    final meters = model.distance * unit.factor;
    final ellipsoid = model.start.ellipsoid;
    final end = model.reverse
        ? await model.course.projectBack(
            start,
            model.bearing,
            meters,
            ellipsoid,
            checkpoint: ctx.checkpoint,
          )
        : model.course.project(start, model.bearing, meters, ellipsoid);
    if (end == null) {
      return const Err(AppException('error_coordinate_not_found'));
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'waypoint_projection.end', output: CoordinateOutput(end)),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(start, 'waypoint_projection.start'),
                MapPoint(
                  end,
                  'waypoint_projection.end',
                  role: MapPointRole.result,
                ),
              ],
              // Rückwärts führt die Linie vom gefundenen Punkt zur Eingabe.
              lines: [
                model.reverse
                    ? model.course.line(end, start, ellipsoid)
                    : model.course.line(start, end, ellipsoid),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(WaypointProjectionTool());
