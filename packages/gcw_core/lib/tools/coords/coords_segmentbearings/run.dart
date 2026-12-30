/// Winkel zwischen zwei Peilungen in gleiche Teile teilen: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/coordinates/segments.dart';
import '../../../src/coords.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

typedef _Side = ({double bearing, Coordinate end});

final class CoordsSegmentbearingsTool
    extends CalcTool<CoordsSegmentbearingsModel> {
  const CoordsSegmentbearingsTool();

  @override
  ToolDefinition get definition => coordsSegmentbearingsDefinition;

  @override
  CoordsSegmentbearingsModel create(FieldValues values) => (
    start: values.coordinate('start'),
    bearing1: values.text('bearing_1'),
    bearing2: values.text('bearing_2'),
    segments: values.integer('segments'),
    distance: values.decimal('distance'),
    unit: values.unit('unit'),
  );

  @override
  Result<ToolOutput> run(CoordsSegmentbearingsModel model, RunContext ctx) =>
      model.start.read().flatMap((start) {
        if (model.distance < 0) {
          return const Err(
            AppException('error_field_range', fields: {'field': 'distance'}),
          );
        }
        final unit = ctx.catalogs.unitCategories
            .firstWhere((c) => c.key == 'length')
            .unitByKey(model.unit);
        final meters = model.distance * unit.factor;
        final ellipsoid = model.start.ellipsoid;
        final formats = ctx.catalogs.coordinateFormats;
        return _side(
          model.bearing1,
          'bearing_1',
          start,
          meters,
          formats,
          ellipsoid,
        ).flatMap(
          (side1) =>
              _side(
                model.bearing2,
                'bearing_2',
                start,
                meters,
                formats,
                ellipsoid,
              ).map(
                (side2) => _output(
                  start,
                  side1,
                  side2,
                  model.segments,
                  meters,
                  ellipsoid,
                ),
              ),
        );
      });

  /// Peilung in Grad und Endpunkt. Die Eingabe ist eine Zahl in Grad oder eine
  /// Koordinate, zu der gepeilt wird.
  static Result<_Side> _side(
    String text,
    String field,
    Coordinate start,
    double distance,
    List<CoordinateFormatInfo> formats,
    Ellipsoid ellipsoid,
  ) {
    final input = text.trim();
    if (RegExp(r'^[+-]?\d+([.,]\d+)?\s*°?$').hasMatch(input)) {
      final bearing = normalizeBearing(
        double.parse(
          input.replaceAll(RegExp(r'\s*°$'), '').replaceAll(',', '.'),
        ),
      );
      return Ok((
        bearing: bearing,
        end: projection(start, bearing, distance, ellipsoid),
      ));
    }
    final end = readCoordinateText(input, formats, ellipsoid);
    if (end == null) {
      return Err(
        AppException('error_segmentbearings_side', fields: {'field': field}),
      );
    }
    return Ok((
      bearing: distanceBearing(start, end, ellipsoid).bearingAToB,
      end: end,
    ));
  }

  static ToolOutput _output(
    Coordinate start,
    _Side side1,
    _Side side2,
    int segments,
    double distance,
    Ellipsoid ellipsoid,
  ) {
    final (:bearings, :angle) = segmentAngle(
      side1.bearing,
      side2.bearing,
      segments,
    );
    final points = [
      for (final bearing in bearings)
        projection(start, bearing, distance, ellipsoid),
    ];
    return SectionsOutput([
      (
        labelKey: 'coords_segmentbearings.angle',
        output: fixedOutput(angle, '°'),
      ),
      if (points.isNotEmpty)
        (
          labelKey: 'coords_segmentbearings.points',
          output: CoordinateListOutput(points),
        ),
      (
        labelKey: 'result.map',
        output: MapOutput(
          MapScene(
            points: [
              MapPoint(start, 'coords_segmentbearings.start'),
              MapPoint(side1.end, 'coords_segmentbearings.end', number: 1),
              for (final (i, point) in points.indexed)
                MapPoint(
                  point,
                  'coords_segmentbearings.point',
                  role: MapPointRole.result,
                  number: i + 1,
                ),
              MapPoint(side2.end, 'coords_segmentbearings.end', number: 2),
            ],
            lines: [
              for (final end in [side1.end, ...points, side2.end])
                Course.geodetic.line(start, end, ellipsoid),
            ],
          ),
        ),
      ),
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsSegmentbearingsTool());
