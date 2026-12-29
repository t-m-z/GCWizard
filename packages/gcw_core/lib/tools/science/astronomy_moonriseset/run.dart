/// Auf- und Untergang des Mondes: das Tool.
library;

import '../../../domain/astronomy/rise_set.dart';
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

final class AstronomyMoonrisesetTool
    extends CalcTool<AstronomyMoonrisesetModel> {
  const AstronomyMoonrisesetTool();

  @override
  ToolDefinition get definition => astronomyMoonrisesetDefinition;

  @override
  AstronomyMoonrisesetModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
  );

  @override
  Result<ToolOutput> run(AstronomyMoonrisesetModel model, RunContext ctx) {
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    return Ok(
      TableOutput(
        const ['astronomy.event', 'astronomy.time'],
        [
          for (final (event, time) in moonEvents(place, time))
            [
              switch (event) {
                SkyEvent.rise => 'astronomy_moonriseset.moonrise',
                SkyEvent.culmination => 'astronomy.culmination',
                SkyEvent.set => 'astronomy_moonriseset.moonset',
              },
              timeText(time, model.zone),
            ],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomyMoonrisesetTool());
