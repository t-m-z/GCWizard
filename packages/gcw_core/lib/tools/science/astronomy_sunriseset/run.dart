/// Auf- und Untergang der Sonne: das Tool.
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

final class AstronomySunrisesetTool extends CalcTool<AstronomySunrisesetModel> {
  const AstronomySunrisesetTool();

  @override
  ToolDefinition get definition => astronomySunrisesetDefinition;

  @override
  AstronomySunrisesetModel create(FieldValues values) => (
    location: values.coordinate('location'),
    date: values.dateTime('date'),
    zone: values.choice('zone'),
  );

  @override
  Result<ToolOutput> run(AstronomySunrisesetModel model, RunContext ctx) {
    final read = readPlaceAndTime(model.location, model.date, model.zone);
    if (read case Err(:final error)) return Err(error);
    final (:place, :time) =
        (read as Ok<({Coordinate place, AstroTime time})>).value;
    const twilights = [
      (-18.0, 'astronomical'),
      (-12.0, 'nautical'),
      (-6.0, 'civil'),
    ];
    final (:noon, :mornings, :evenings) = sunTimes(place, time, [
      for (final (altitude, _) in twilights) altitude,
      null,
    ]);
    final height = SkyPosition(SkyBody.sun, place, noon).altitude;
    String text(AstroTime? time) => timeText(time, model.zone);
    return Ok(
      TableOutput(
        const ['astronomy.event', 'astronomy.time'],
        [
          for (final (altitude, name) in twilights)
            ['astronomy_sunriseset.${name}_morning', text(mornings[altitude])],
          ['astronomy_sunriseset.sunrise', text(mornings[null])],
          ['astronomy.culmination', text(noon)],
          ['astronomy_sunriseset.sunset', text(evenings[null])],
          for (final (altitude, name) in twilights.reversed)
            ['astronomy_sunriseset.${name}_evening', text(evenings[altitude])],
          ['astronomy_sunriseset.height', degreesText(height)],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomySunrisesetTool());
