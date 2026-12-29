/// Stand und Phase des Mondes: das Tool.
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

final class AstronomyMoonpositionTool
    extends CalcTool<AstronomyMoonpositionModel> {
  const AstronomyMoonpositionTool();

  @override
  ToolDefinition get definition => astronomyMoonpositionDefinition;

  @override
  AstronomyMoonpositionModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
  );

  @override
  Result<ToolOutput> run(AstronomyMoonpositionModel model, RunContext ctx) {
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    final position = SkyPosition(SkyBody.moon, place, time);
    final phase = _phase(moonPhaseAngle(time));
    return Ok(
      SectionsOutput([
        (
          labelKey: 'astronomy_moonposition.phase',
          output: TableOutput(
            const [
              'astronomy_moonposition.phase',
              'astronomy_moonposition.number',
            ],
            [
              ['astronomy_moonposition.phase_$phase', '$phase'],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'astronomy_moonposition.position',
          output: TableOutput(
            const ['astronomy.quantity', 'astronomy.value'],
            [
              ['astronomy.azimuth', degreesText(position.azimuth)],
              ['astronomy.altitude', degreesText(position.altitude)],
              [
                'astronomy.ecliptic_longitude',
                degreesText(position.eclipticLongitude),
              ],
              [
                'astronomy.ecliptic_latitude',
                degreesText(position.eclipticLatitude),
              ],
              ['astronomy.right_ascension', hoursText(position.rightAscension)],
              ['astronomy.declination', degreesText(position.declination)],
              [
                'astronomy.diameter',
                '${(position.diameter * 60).toStringAsFixed(2)}′',
              ],
              [
                'astronomy.distance_centers',
                '${position.distanceFromEarthCenter.toStringAsFixed(2)} km',
              ],
              [
                'astronomy.distance',
                '${position.distance.toStringAsFixed(2)} km',
              ],
              [
                'astronomy.distance_surface',
                '${position.distanceToSurface.toStringAsFixed(2)} km',
              ],
              [
                'astronomy_moonposition.age',
                '${moonAge(time).toStringAsFixed(2)} d',
              ],
              [
                'astronomy_moonposition.illumination',
                '${(moonIllumination(time) * 100).toStringAsFixed(2)} %',
              ],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }

  /// 1 ist Neumond, 3 Erstes Viertel, 5 Vollmond, 7 Letztes Viertel; sie gelten je
  /// 6° davor und danach, also etwa einen Tag. Dazwischen liegen 2, 4, 6 und 8.
  static int _phase(double angle) {
    final quarter = (angle / 90).round();
    if ((angle - quarter * 90).abs() < 6) return quarter % 4 * 2 + 1;
    return angle ~/ 90 * 2 + 2;
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomyMoonpositionTool());
