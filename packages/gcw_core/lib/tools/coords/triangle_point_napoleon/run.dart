/// Napoleon-Punkte eines Dreiecks aus Koordinaten: das Tool.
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

final class TrianglePointNapoleonTool
    extends CalcTool<TrianglePointNapoleonModel> {
  const TrianglePointNapoleonTool();

  @override
  ToolDefinition get definition => trianglePointNapoleonDefinition;

  @override
  TrianglePointNapoleonModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointNapoleonModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final points = [
      for (final (outer, labelKey) in const [
        (true, 'triangle_point_napoleon.outer'),
        (false, 'triangle_point_napoleon.inner'),
      ])
        if (triangle.napoleon(outer: outer) case final found?)
          (labelKey: labelKey, found: found),
    ];
    if (points.isEmpty) return const Err(noTriangleResult);
    return Ok(
      SectionsOutput([
        for (final (:labelKey, :found) in points) ...[
          (labelKey: labelKey, output: CoordinateOutput(found.point)),
          (
            labelKey: '${labelKey}_deviation',
            output: lengthOutput(found.deviation, 'meter', ctx),
          ),
        ],
        triangleMap(
          triangle,
          results: [
            for (final (:labelKey, :found) in points)
              MapPoint(found.point, labelKey, role: MapPointRole.result),
          ],
          lines: [
            for (final (labelKey: _, :found) in points)
              for (final (from, to) in found.lines)
                Course.geodetic.line(from, to, triangle.ellipsoid),
          ],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointNapoleonTool());
