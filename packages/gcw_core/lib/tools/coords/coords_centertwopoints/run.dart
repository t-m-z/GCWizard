/// Mittelpunkt zwischen zwei Koordinaten: das Tool.
library;

import '../../../domain/coordinates/center.dart';
import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsCentertwopointsTool
    extends CalcTool<CoordsCentertwopointsModel> {
  const CoordsCentertwopointsTool();

  @override
  ToolDefinition get definition => coordsCentertwopointsDefinition;

  @override
  CoordsCentertwopointsModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsCentertwopointsModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b]);
    if (read case Err(:final error)) return Err(error);
    final [a, b] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.a.ellipsoid;
    final (:center, :distance) = centerOfTwo(a, b, ellipsoid);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'coords_centertwopoints.center',
          output: CoordinateOutput(center),
        ),
        (
          labelKey: 'coords_centertwopoints.distance',
          output: lengthOutput(distance, model.unit, ctx),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(a, 'coords_centertwopoints.a'),
                MapPoint(b, 'coords_centertwopoints.b'),
                MapPoint(
                  center,
                  'coords_centertwopoints.center',
                  role: MapPointRole.result,
                ),
              ],
              lines: [
                for (final point in [a, b])
                  Course.geodetic.line(point, center, ellipsoid),
                circleLine(center, distance, ellipsoid),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsCentertwopointsTool());
