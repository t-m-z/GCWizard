/// Ankreise eines Dreiecks aus Koordinaten: das Tool.
library;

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

final class TrianglePointExcirclesTool
    extends CalcTool<TrianglePointExcirclesModel> {
  const TrianglePointExcirclesTool();

  @override
  ToolDefinition get definition => trianglePointExcirclesDefinition;

  @override
  TrianglePointExcirclesModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointExcirclesModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final circles = triangle.excircles.nonNulls.toList();
    if (circles.length < 3) return const Err(noTriangleResult);
    // Der Ankreis i berührt eine Seite selbst, die anderen verlängert.
    const own = [1, 2, 0];
    final touchpoints = [
      for (final (i, circle) in circles.indexed) circle.touchpoints[own[i]],
    ];
    final extended = [
      for (final (i, circle) in circles.indexed)
        for (final (side, point) in circle.touchpoints.indexed)
          if (side != own[i]) (circle: i, side: side, point: point),
    ];
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_excircles.centers',
          output: CoordinateListOutput(
            [for (final circle in circles) circle.center],
            details: (
              labelKey: 'triangle.radius',
              values: [
                for (final circle in circles)
                  lengthOutput(circle.radius, model.unit, ctx).display,
              ],
            ),
          ),
        ),
        (
          labelKey: 'triangle.touchpoints',
          output: CoordinateListOutput(
            touchpoints,
            details: (
              labelKey: 'triangle.side',
              values: [for (final side in own) triangleSides[side]],
            ),
          ),
        ),
        (
          labelKey: 'triangle_point_excircles.extended',
          output: CoordinateListOutput(
            [for (final touch in extended) touch.point],
            details: (
              labelKey: 'triangle_point_excircles.circle_side',
              values: [
                for (final touch in extended)
                  '${touch.circle + 1}, ${triangleSides[touch.side]}',
              ],
            ),
          ),
        ),
        triangleMap(
          triangle,
          results: [
            for (final (i, circle) in circles.indexed)
              MapPoint(
                circle.center,
                'triangle_point_excircles.center',
                number: i + 1,
                role: MapPointRole.result,
              ),
            for (final (i, point) in touchpoints.indexed)
              MapPoint(
                point,
                'triangle.touchpoint',
                number: i + 1,
                role: MapPointRole.result,
              ),
            for (final (i, touch) in extended.indexed)
              MapPoint(
                touch.point,
                'triangle_point_excircles.extended_point',
                number: i + 1,
                role: MapPointRole.result,
              ),
          ],
          lines: [
            for (final circle in circles)
              circleLine(circle.center, circle.radius, triangle.ellipsoid),
          ],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointExcirclesTool());
