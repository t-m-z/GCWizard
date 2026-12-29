/// Zufällige Kommazahlen: das Tool.
library;

import 'dart:math';

import '../../../domain/measures/measures.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerDoubleTool extends CalcTool<RandomizerDoubleModel> {
  const RandomizerDoubleTool();

  @override
  ToolDefinition get definition => randomizerDoubleDefinition;

  @override
  RandomizerDoubleModel create(FieldValues values) => (
    count: values.integer('count'),
    from: values.decimal('from'),
    to: values.decimal('to'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerDoubleModel model, RunContext ctx) {
    final random = SeededRandom(model.seed);
    final low = min(model.from, model.to), high = max(model.from, model.to);
    // Der Abstand allein kann bei riesigen Zahlen überlaufen.
    final numbers = [
      for (var i = 0; i < model.count; i++)
        switch (random.nextDouble()) {
          final part => low * (1 - part) + high * part,
        },
    ];
    final sum = numbers.fold(0.0, (sum, number) => sum + number);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer.result',
          output: TextOutput(
            numbers.map((number) => decimalText(number, 10)).join('\n'),
          ),
        ),
        if (numbers.length > 1) ...[
          (
            labelKey: 'randomizer_double.sum',
            output: TextOutput(decimalText(sum, 10)),
          ),
          (
            labelKey: 'randomizer_double.average',
            output: TextOutput(decimalText(sum / numbers.length, 10)),
          ),
        ],
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerDoubleTool());
