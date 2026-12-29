/// Ganze Zufallszahlen. Der Zufall kommt aus der Startzahl (RUN-006).
library;

import 'dart:math';

import '../../../domain/crosstotals/output.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerIntegerTool extends CalcTool<RandomizerIntegerModel> {
  const RandomizerIntegerTool();

  @override
  ToolDefinition get definition => randomizerIntegerDefinition;

  @override
  RandomizerIntegerModel create(FieldValues values) => (
    count: values.integer('count'),
    repeat: values.flag('repeat'),
    from: values.integer('from'),
    to: values.integer('to'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerIntegerModel model, RunContext ctx) {
    // Auch vertauschte Grenzen gelten.
    final low = min(model.from, model.to);
    final high = max(model.from, model.to);
    final values = [
      for (final value in SeededRandom(
        model.seed,
      ).draw(model.count, high - low + 1, repeat: model.repeat))
        low + value,
    ];
    return Ok(
      SectionsOutput([
        (
          labelKey: values.length < model.count
              ? 'randomizer.result_all'
              : 'randomizer.result',
          output: TextOutput(values.join(' ')),
        ),
        ...crosstotalSections([
          CrosstotalGroup(values),
        ], CrosstotalKind.numbers),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerIntegerTool());
