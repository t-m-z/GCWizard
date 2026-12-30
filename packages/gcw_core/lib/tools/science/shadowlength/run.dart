/// Länge und Richtung eines Schattens: das Tool.
library;

import 'dart:math';

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/measures/measures.dart';
import '../../../src/map_scene.dart';
import '../../../domain/astronomy/astronomy.dart';
import '../../../domain/astronomy/texts.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ShadowlengthTool extends CalcTool<ShadowlengthModel> {
  const ShadowlengthTool();

  @override
  ToolDefinition get definition => shadowlengthDefinition;

  @override
  ShadowlengthModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
    height: values.decimal('height'),
    unit: values.unit('unit'),
  );

  @override
  Result<ToolOutput> run(ShadowlengthModel model, RunContext ctx) {
    final negative = negativeValue({'height': model.height});
    if (negative != null) return Err(negative);
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    final sun = SkyPosition(SkyBody.sun, place, time);
    if (sun.altitude <= 0) return const Err(AppException('error_no_shadow'));
    final height = model.height * lengthUnit(model.unit, ctx).factor;
    final length = height / tan(degToRadian(sun.altitude));
    final bearing = normalizeBearing(sun.azimuth + 180);
    final ellipsoid = model.location.ellipsoid;
    final tip = projection(place, bearing, length, ellipsoid);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'shadowlength.length',
          output: lengthOutput(length, model.unit, ctx),
        ),
        (labelKey: 'shadowlength.bearing', output: fixedOutput(bearing, '°')),
        (labelKey: 'shadowlength.tip', output: CoordinateOutput(tip)),
        (
          labelKey: 'shadowlength.sun',
          output: TableOutput(
            const ['astronomy.quantity', 'astronomy.value'],
            [
              ['astronomy.azimuth', degreesText(sun.azimuth)],
              ['astronomy.altitude', degreesText(sun.altitude)],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(place, 'astronomy.location'),
                MapPoint(tip, 'shadowlength.tip', role: MapPointRole.result),
              ],
              lines: [Course.geodetic.line(place, tip, ellipsoid)],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(ShadowlengthTool());
