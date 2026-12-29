/// Höhenschnittpunkt eines Dreiecks aus Koordinaten: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/output.dart';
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

final class TrianglePointOrthocenterTool
    extends CalcTool<TrianglePointOrthocenterModel> {
  const TrianglePointOrthocenterTool();

  @override
  ToolDefinition get definition => trianglePointOrthocenterDefinition;

  @override
  TrianglePointOrthocenterModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointOrthocenterModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final found = triangle.orthocenter;
    if (found == null) return const Err(noTriangleResult);
    final (:point, :deviation, :lines) = found;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_orthocenter.orthocenter',
          output: CoordinateOutput(point),
        ),
        (
          labelKey: 'triangle.deviation',
          output: lengthOutput(deviation, 'meter', ctx),
        ),
        triangleMap(
          triangle,
          results: [
            MapPoint(
              point,
              'triangle_point_orthocenter.orthocenter',
              role: MapPointRole.result,
            ),
          ],
          lines: [
            for (final (from, _) in lines)
              Course.geodetic.line(from, point, triangle.ellipsoid),
          ],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointOrthocenterTool());
