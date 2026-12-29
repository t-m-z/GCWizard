/// Strecke in gleich lange Abschnitte teilen: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/coordinates/segments.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsSegmentlineTool extends CalcTool<CoordsSegmentlineModel> {
  const CoordsSegmentlineTool();

  @override
  ToolDefinition get definition => coordsSegmentlineDefinition;

  @override
  CoordsSegmentlineModel create(FieldValues values) => (
    start: values.coordinate('start'),
    end: values.coordinate('end'),
    segments: values.integer('segments'),
    unit: values.unit('unit'),
  );

  @override
  Result<ToolOutput> run(CoordsSegmentlineModel model, RunContext ctx) =>
      readCoordinates([model.start, model.end]).map((read) {
        final [start, end] = read;
        const ellipsoid = Ellipsoid.wgs84;
        final (:points, :length) = segmentLine(
          start,
          end,
          model.segments,
          ellipsoid,
        );
        return SectionsOutput([
          (
            labelKey: 'coords_segmentline.length',
            output: lengthOutput(length, model.unit, ctx),
          ),
          (
            labelKey: 'coords_segmentline.dividers',
            output: CoordinateListOutput(points),
          ),
          (
            labelKey: 'result.map',
            output: MapOutput(
              MapScene(
                points: [
                  MapPoint(start, 'coords_segmentline.start'),
                  for (final (i, point) in points.indexed)
                    MapPoint(
                      point,
                      'coords_segmentline.divider',
                      role: MapPointRole.result,
                      number: i + 1,
                    ),
                  MapPoint(end, 'coords_segmentline.end'),
                ],
                lines: [Course.geodetic.line(start, end, ellipsoid)],
              ),
            ),
          ),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(CoordsSegmentlineTool());
