/// Würfel werfen. Der Zufall kommt aus der Startzahl (RUN-006).
library;

import '../../../domain/crosstotals/output.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerDiceTool extends CalcTool<RandomizerDiceModel> {
  const RandomizerDiceTool();

  @override
  ToolDefinition get definition => randomizerDiceDefinition;

  @override
  RandomizerDiceModel create(FieldValues values) => (
    count: values.integer('count'),
    sides: int.parse(values.choice('sides').substring(1)),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerDiceModel model, RunContext ctx) {
    final values = [
      for (final value in SeededRandom(
        model.seed,
      ).draw(model.count, model.sides, repeat: true))
        value + 1,
    ];
    return Ok(
      SectionsOutput([
        (labelKey: 'randomizer.result', output: TextOutput(values.join(' '))),
        ...crosstotalSections([
          CrosstotalGroup(values),
        ], CrosstotalKind.numbers),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerDiceTool());
