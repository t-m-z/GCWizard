/// Schwerpunkt mehrerer Koordinaten: das Tool.
library;

import '../../../domain/coordinates/center.dart';
import '../../../domain/coordinates/input.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsCentroidCenterofgravityTool
    extends CalcTool<CoordsCentroidCenterofgravityModel> {
  const CoordsCentroidCenterofgravityTool();

  @override
  ToolDefinition get definition => coordsCentroidCenterofgravityDefinition;

  @override
  CoordsCentroidCenterofgravityModel create(FieldValues values) => (
    coordinates: values.text('coordinates'),
    ellipsoid: values.ellipsoid('ellipsoid'),
  );

  @override
  Result<ToolOutput> run(
    CoordsCentroidCenterofgravityModel model,
    RunContext ctx,
  ) =>
      readCoordinateLines(
        model.coordinates,
        'coordinates',
        ctx.catalogs.coordinateFormats,
        model.ellipsoid,
      ).flatMap((points) {
        if (points.isEmpty) return const Ok(TextOutput(''));
        final center = centerOfGravity(points);
        if (center == null) {
          return const Err(AppException('error_coordinates_balanced'));
        }
        return Ok(
          SectionsOutput([
            (
              labelKey: 'coords_centroid_centerofgravity.centroid',
              output: CoordinateOutput(center),
            ),
            (
              labelKey: 'result.map',
              output: MapOutput(
                MapScene(
                  points: [
                    for (final (i, point) in points.indexed)
                      MapPoint(point, 'result.coordinate', number: i + 1),
                    MapPoint(
                      center,
                      'coords_centroid_centerofgravity.centroid',
                      role: MapPointRole.result,
                    ),
                  ],
                ),
              ),
            ),
          ]),
        );
      });
}

ToolEntry createEntry() => const ToolEntry(CoordsCentroidCenterofgravityTool());
