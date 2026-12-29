/// Windchill: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/weather/weather.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class WindchillTool extends CalcTool<WindchillModel> {
  const WindchillTool();

  @override
  ToolDefinition get definition => windchillDefinition;

  @override
  WindchillModel create(FieldValues values) => (
    temperature: values.decimal('temperature'),
    unit: values.unit('temperature_unit'),
    windSpeed: values.decimal('wind_speed'),
    windUnit: values.unit('wind_unit'),
    outputUnit: values.unit('output_unit'),
  );

  @override
  Result<ToolOutput> run(WindchillModel model, RunContext ctx) =>
      airTemperature(ctx, model.temperature, model.unit).flatMap((celsius) {
        final wind = toBaseUnit(
          model.windSpeed,
          unitOf(ctx, 'velocity', model.windUnit),
        );
        if (!(wind >= 0 && wind <= 100)) {
          return const Err(
            AppException('error_weather_wind', fields: {'field': 'wind_speed'}),
          );
        }
        final value = windchill(celsius, wind);
        // Ein Zehntausendstel Spielraum für das Umrechnen der Einheit.
        final limits = [
          if (celsius > 10) 'windchill.high_temperature',
          if (wind * 3.6 < 4.9999) 'windchill.low_wind',
        ];
        return Ok(
          weatherOutput(
            'windchill.result',
            measureOutput(value, unitOf(ctx, 'temperature', model.outputUnit)),
            [
              if (limits.isEmpty)
                weatherHint(value, 'windchill.index_darkblue', const [
                  (-49, 'windchill.index_blue'),
                  (-27, 'windchill.index_lightblue'),
                  (-18, 'windchill.index_white'),
                ])
              else
                ...limits,
            ],
          ),
        );
      });
}

ToolEntry createEntry() => const ToolEntry(WindchillTool());
