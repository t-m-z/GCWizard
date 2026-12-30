/// Punkt mit gleichem Abstand zu drei Koordinaten: das Tool.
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

final class CoordsCenterthreepointsTool
    extends CalcTool<CoordsCenterthreepointsModel> {
  const CoordsCenterthreepointsTool();

  @override
  ToolDefinition get definition => coordsCenterthreepointsDefinition;

  @override
  CoordsCenterthreepointsModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsCenterthreepointsModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b, model.c]);
    if (read case Err(:final error)) return Err(error);
    final [a, b, c] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.a.ellipsoid;
    final (:center, :distance) = await centerOfThree(
      a,
      b,
      c,
      ellipsoid,
      checkpoint: ctx.checkpoint,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'coords_centerthreepoints.center',
          output: CoordinateOutput(center),
        ),
        (
          labelKey: 'coords_centerthreepoints.distance',
          output: lengthOutput(distance, model.unit, ctx),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(a, 'coords_centerthreepoints.a'),
                MapPoint(b, 'coords_centerthreepoints.b'),
                MapPoint(c, 'coords_centerthreepoints.c'),
                MapPoint(
                  center,
                  'coords_centerthreepoints.center',
                  role: MapPointRole.result,
                ),
              ],
              lines: [
                for (final point in [a, b, c])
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

ToolEntry createEntry() => const ToolEntry(CoordsCenterthreepointsTool());
