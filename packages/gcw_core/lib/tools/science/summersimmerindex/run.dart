/// Summer Simmer Index: das Tool.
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

final class SummerSimmerIndexTool extends CalcTool<SummerSimmerIndexModel> {
  const SummerSimmerIndexTool();

  @override
  ToolDefinition get definition => summerSimmerIndexDefinition;

  @override
  SummerSimmerIndexModel create(FieldValues values) => (
    temperature: values.decimal('temperature'),
    unit: values.unit('temperature_unit'),
    humidity: values.decimal('humidity'),
    outputUnit: values.unit('output_unit'),
  );

  @override
  Result<ToolOutput> run(SummerSimmerIndexModel model, RunContext ctx) =>
      air(ctx, model.temperature, model.unit, model.humidity).map((air) {
        final value = summerSimmerIndex(air);
        final unit = unitOf(ctx, 'temperature', model.outputUnit);
        final limits = [
          if (air.celsius < 18) 'summersimmerindex.low_temperature',
          if (air.humidity < 40) 'summersimmerindex.low_humidity',
        ];
        return weatherOutput(
          'summersimmerindex.result',
          measureOutput(value, unit),
          [
            if (limits.isEmpty)
              weatherHint(value, 'summersimmerindex.index_1', const [
                (25, 'summersimmerindex.index_2'),
                (28.3, 'summersimmerindex.index_3'),
                (32.8, 'summersimmerindex.index_4'),
                (37.8, 'summersimmerindex.index_5'),
                (44.4, 'summersimmerindex.index_6'),
                (51.7, 'summersimmerindex.index_7'),
                (65.5, 'summersimmerindex.index_8'),
              ])
            else
              ...limits,
          ],
        );
      });
}

ToolEntry createEntry() => const ToolEntry(SummerSimmerIndexTool());
