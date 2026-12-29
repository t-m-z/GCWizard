/// Zufallsbuchstaben. Der Zufall kommt aus der Startzahl (RUN-006).
library;

import '../../../domain/crosstotals/output.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'alphabets.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerLetterTool extends CalcTool<RandomizerLetterModel> {
  const RandomizerLetterTool();

  @override
  ToolDefinition get definition => randomizerLetterDefinition;

  @override
  RandomizerLetterModel create(FieldValues values) => (
    count: values.integer('count'),
    repeat: values.flag('repeat'),
    alphabet: values.choice('alphabet'),
    letterCase: values.choice('case'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerLetterModel model, RunContext ctx) {
    final alphabet = randomizerAlphabets[model.alphabet]!.entries.toList();
    final pool = [
      if (model.letterCase != 'small') ...alphabet,
      if (model.letterCase != 'capital')
        for (final MapEntry(:key, :value) in alphabet)
          MapEntry(key.toLowerCase(), value),
    ];
    final letters = [
      for (final index in SeededRandom(
        model.seed,
      ).draw(model.count, pool.length, repeat: model.repeat))
        pool[index],
    ];
    final text = letters.map((letter) => letter.key).join();
    return Ok(
      SectionsOutput([
        (
          labelKey: letters.length < model.count
              ? 'randomizer.result_all'
              : 'randomizer.result',
          output: TextOutput(text),
        ),
        ...crosstotalSections([
          CrosstotalGroup([
            for (final letter in letters) letter.value,
          ], text: text),
        ], CrosstotalKind.letters),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerLetterTool());
