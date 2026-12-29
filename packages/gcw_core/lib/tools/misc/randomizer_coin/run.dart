/// Münze werfen: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _heads = 'randomizer_coin.heads';
const _tails = 'randomizer_coin.tails';
const _edge = 'randomizer_coin.edge';

final class RandomizerCoinTool extends CalcTool<RandomizerCoinModel> {
  const RandomizerCoinTool();

  @override
  ToolDefinition get definition => randomizerCoinDefinition;

  @override
  RandomizerCoinModel create(FieldValues values) =>
      (count: values.integer('count'), seed: values.integer('seed'));

  @override
  Result<ToolOutput> run(RandomizerCoinModel model, RunContext ctx) {
    final random = SeededRandom(model.seed);
    // Wie in der alten App: Einmal von 2501 Würfen bleibt sie auf der Kante.
    final tosses = [
      for (var i = 0; i < model.count; i++)
        switch (random.nextInt(2501)) {
          0 => _edge,
          final value when value.isEven => _tails,
          _ => _heads,
        },
    ];
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer.result',
          output: TableOutput(
            const ['randomizer_coin.side', 'randomizer.count'],
            [
              for (final side in const [_tails, _heads, _edge])
                if (side != _edge || tosses.contains(_edge))
                  [side, '${tosses.where((toss) => toss == side).length}'],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'randomizer_coin.tosses',
          output: TableOutput(
            const ['result.number', 'randomizer_coin.side'],
            [
              for (final (i, toss) in tosses.indexed) ['${i + 1}', toss],
            ],
            translatedColumns: const {1},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerCoinTool());
