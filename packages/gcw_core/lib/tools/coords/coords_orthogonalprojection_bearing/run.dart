/// Lot auf eine Linie aus Startpunkt und Peilung: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/intersections.dart';
import '../../../domain/coordinates/output.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsOrthogonalprojectionBearingTool
    extends CalcTool<CoordsOrthogonalprojectionBearingModel> {
  const CoordsOrthogonalprojectionBearingTool();

  @override
  ToolDefinition get definition => coordsOrthogonalprojectionBearingDefinition;

  @override
  CoordsOrthogonalprojectionBearingModel create(FieldValues values) => (
    point: values.coordinate('point'),
    start: values.coordinate('start'),
    bearing: values.decimal('bearing'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsOrthogonalprojectionBearingModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.point, model.start]);
    if (read case Err(:final error)) return Err(error);
    final [point, start] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.point.ellipsoid;
    final foot = orthogonalProjection(point, (
      start: start,
      bearing: model.bearing,
    ), ellipsoid);
    return Ok(
      pointsOutput(
        [foot],
        labelKey: 'coords_orthogonalprojection_bearing.foot',
        inputs: [
          MapPoint(point, 'coords_orthogonalprojection_bearing.point'),
          MapPoint(start, 'coords_orthogonalprojection_bearing.start'),
        ],
        lines: [
          Course.geodetic.line(start, foot, ellipsoid),
          Course.geodetic.line(point, foot, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() =>
    const ToolEntry(CoordsOrthogonalprojectionBearingTool());
