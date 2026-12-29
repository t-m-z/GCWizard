/// Schwerpunkt eines Dreiecks aus Koordinaten: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../src/map_scene.dart';
import '../../../domain/triangles/input_output.dart';
import '../../../domain/triangles/triangle.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TrianglePointCenterofgravityTool
    extends CalcTool<TrianglePointCenterofgravityModel> {
  const TrianglePointCenterofgravityTool();

  @override
  ToolDefinition get definition => trianglePointCenterofgravityDefinition;

  @override
  TrianglePointCenterofgravityModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointCenterofgravityModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final center = triangle.centroid;
    if (center == null) return const Err(noTriangleResult);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_centerofgravity.center',
          output: CoordinateOutput(center),
        ),
        triangleMap(
          triangle,
          results: [
            MapPoint(
              center,
              'triangle_point_centerofgravity.center',
              role: MapPointRole.result,
            ),
          ],
          lines: [
            for (final corner in triangle.corners)
              Course.geodetic.line(corner, center, triangle.ellipsoid),
          ],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointCenterofgravityTool());
