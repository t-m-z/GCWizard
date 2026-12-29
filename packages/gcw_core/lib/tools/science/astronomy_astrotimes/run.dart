/// Astronomische Zeitangaben: das Tool.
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

final class AstronomyAstrotimesTool extends CalcTool<AstronomyAstrotimesModel> {
  const AstronomyAstrotimesTool();

  @override
  ToolDefinition get definition => astronomyAstrotimesDefinition;

  @override
  AstronomyAstrotimesModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
  );

  @override
  Result<ToolOutput> run(AstronomyAstrotimesModel model, RunContext ctx) {
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    String text(double value) => value.toStringAsFixed(6);
    final julian = time.ut + 2451545;
    const id = 'astronomy_astrotimes';
    return Ok(
      TableOutput(
        const ['astronomy.quantity', 'astronomy.value'],
        [
          ['$id.utc', timeText(time, 'utc')],
          ['$id.gast', hoursText(time.siderealTime)],
          [
            '$id.last',
            hoursText((time.siderealTime + place.longitude / 15) % 24),
          ],
          ['$id.jd_ut', text(julian)],
          ['$id.jd_tt', text(time.tt + 2451545)],
          ['$id.delta_t', '${text(time.deltaT)} s'],
          ['$id.jd2000_ut', text(time.ut)],
          ['$id.jd2000_tt', text(time.tt)],
          ['$id.rjd', text(julian - 2400000)],
          ['$id.mjd', text(julian - 2400000.5)],
          ['$id.tjd', '${(julian - 2440000.5).floor()}'],
          ['$id.dublin', text(julian - 2415020)],
          ['$id.cnes', text(julian - 2433282.5)],
          ['$id.ccsds', text(julian - 2436204.5)],
          ['$id.mjd2000', text(julian - 2451544.5)],
          ['$id.centuries', text(time.julianCenturies)],
          ['$id.millennia', text(time.julianMillennia)],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomyAstrotimesTool());
