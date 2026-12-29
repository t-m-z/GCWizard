/// Koordinate in ein anderes Bezugssystem umrechnen: das Tool.
library;

import '../../../domain/coordinates/datum_shift.dart';
import '../../../src/coords.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

Ellipsoid _ellipsoid(DatumShift? datum) =>
    datum == null ? Ellipsoid.wgs84 : ellipsoidByName(datum.from)!;

final class CoordsEllipsoidtransformTool
    extends CalcTool<CoordsEllipsoidtransformModel> {
  const CoordsEllipsoidtransformTool();

  @override
  ToolDefinition get definition => coordsEllipsoidtransformDefinition;

  @override
  CoordsEllipsoidtransformModel create(FieldValues values) => (
    coordinate: values.coordinate('coordinate'),
    from: values.choice('from'),
    to: values.choice('to'),
  );

  @override
  Result<ToolOutput> run(CoordsEllipsoidtransformModel model, RunContext ctx) {
    final from = datums[model.from], to = datums[model.to];
    final CoordinateValue(:format, :options) = model.coordinate;
    if (from != null && !format.anyEllipsoid) {
      return const Err(
        AppException(
          'error_coords_ellipsoidtransform_format',
          fields: {'field': 'from'},
        ),
      );
    }
    final read = CoordinateValue(
      'coordinate',
      format,
      CoordinateOptions(subtype: options.subtype, ellipsoid: _ellipsoid(from)),
      model.coordinate.text,
    ).read();
    if (read case Err(:final error)) return Err(error);
    var point = (read as Ok<Coordinate>).value;
    // Der Weg führt immer über WGS84.
    if (from != null) point = shiftDatum(point, from, back: false);
    final wgs84 = point;
    if (to != null) point = shiftDatum(point, to, back: true);
    final ellipsoid = _ellipsoid(to);
    return Ok(
      SectionsOutput([
        if (to == null)
          (
            labelKey: 'coords_ellipsoidtransform.result',
            output: CoordinateOutput(point),
          )
        else
          // Die Formatwahl der App rechnet mit WGS84. Formate mit eigenem
          // Bezugssystem wie Gauß-Krüger und Codes wie Geohash passen hier nicht.
          for (final format in ctx.catalogs.coordinateFormats)
            if (format.anyEllipsoid)
              (
                labelKey: format.titleKey,
                output: TextOutput(
                  format.format(point, CoordinateOptions(ellipsoid: ellipsoid)),
                ),
              ),
        (
          labelKey: 'coords_ellipsoidtransform.ellipsoid',
          output: TextOutput(ellipsoid.name),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [MapPoint(wgs84, 'coords_ellipsoidtransform.coordinate')],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsEllipsoidtransformTool());
