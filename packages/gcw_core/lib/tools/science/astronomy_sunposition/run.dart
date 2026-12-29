/// Stand der Sonne: das Tool.
library;

import '../../../domain/astronomy/astronomy.dart';
import '../../../domain/astronomy/texts.dart';
import '../../../src/coordinate.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AstronomySunpositionTool
    extends CalcTool<AstronomySunpositionModel> {
  const AstronomySunpositionTool();

  @override
  ToolDefinition get definition => astronomySunpositionDefinition;

  @override
  AstronomySunpositionModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
  );

  @override
  Result<ToolOutput> run(AstronomySunpositionModel model, RunContext ctx) {
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    final position = SkyPosition(SkyBody.sun, place, time);
    return Ok(
      TableOutput(
        const ['astronomy.quantity', 'astronomy.value'],
        [
          ['astronomy.azimuth', degreesText(position.azimuth)],
          ['astronomy.altitude', degreesText(position.altitude)],
          [
            'astronomy.diameter',
            '${(position.diameter * 60).toStringAsFixed(2)}′',
          ],
          [
            'astronomy.ecliptic_longitude',
            degreesText(position.eclipticLongitude),
          ],
          ['astronomy.right_ascension', hoursText(position.rightAscension)],
          ['astronomy.declination', degreesText(position.declination)],
          [
            'astronomy.distance_centers',
            '${position.distanceFromEarthCenter.toStringAsFixed(2)} km',
          ],
          ['astronomy.distance', '${position.distance.toStringAsFixed(2)} km'],
          [
            'astronomy.distance_surface',
            '${position.distanceToSurface.toStringAsFixed(2)} km',
          ],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomySunpositionTool());
