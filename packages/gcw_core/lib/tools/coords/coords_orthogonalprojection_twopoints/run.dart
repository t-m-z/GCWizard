/// Lot auf eine Linie durch zwei Punkte: das Tool.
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

final class CoordsOrthogonalprojectionTwopointsTool
    extends CalcTool<CoordsOrthogonalprojectionTwopointsModel> {
  const CoordsOrthogonalprojectionTwopointsTool();

  @override
  ToolDefinition get definition =>
      coordsOrthogonalprojectionTwopointsDefinition;

  @override
  CoordsOrthogonalprojectionTwopointsModel create(FieldValues values) => (
    point: values.coordinate('point'),
    start: values.coordinate('start'),
    end: values.coordinate('end'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsOrthogonalprojectionTwopointsModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.point, model.start, model.end]);
    if (read case Err(:final error)) return Err(error);
    final [point, start, end] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.point.ellipsoid;
    if (equalsCoordinate(start, end)) {
      return const Err(
        AppException('error_points_equal', fields: {'field': 'end'}),
      );
    }
    final bearing = distanceBearing(start, end, ellipsoid).bearingAToB;
    final foot = orthogonalProjection(point, (
      start: start,
      bearing: bearing,
    ), ellipsoid);
    return Ok(
      pointsOutput(
        [foot],
        labelKey: 'coords_orthogonalprojection_twopoints.foot',
        inputs: [
          MapPoint(point, 'coords_orthogonalprojection_twopoints.point'),
          MapPoint(start, 'coords_orthogonalprojection_twopoints.start'),
          MapPoint(end, 'coords_orthogonalprojection_twopoints.end'),
        ],
        lines: [
          Course.geodetic.line(start, end, ellipsoid),
          Course.geodetic.line(point, foot, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() =>
    const ToolEntry(CoordsOrthogonalprojectionTwopointsTool());
