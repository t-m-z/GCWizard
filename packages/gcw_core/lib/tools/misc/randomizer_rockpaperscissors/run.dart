/// Schere, Stein, Papier: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _signs = ['rock', 'paper', 'scissors', 'lizard', 'spock'];

/// Was ein Zeichen schlägt.
const _beats = {
  'rock': {'scissors', 'lizard'},
  'paper': {'rock', 'spock'},
  'scissors': {'paper', 'lizard'},
  'lizard': {'paper', 'spock'},
  'spock': {'rock', 'scissors'},
};

final class RandomizerRockpaperscissorsTool
    extends CalcTool<RandomizerRockpaperscissorsModel> {
  const RandomizerRockpaperscissorsTool();

  @override
  ToolDefinition get definition => randomizerRockpaperscissorsDefinition;

  @override
  RandomizerRockpaperscissorsModel create(FieldValues values) => (
    count: values.integer('count'),
    withSpock: values.choice('version') == 'spock',
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(
    RandomizerRockpaperscissorsModel model,
    RunContext ctx,
  ) {
    final random = SeededRandom(model.seed);
    final signs = model.withSpock ? _signs : _signs.sublist(0, 3);
    final games = [
      for (var i = 0; i < model.count; i++)
        switch ((
          signs[random.nextInt(signs.length)],
          signs[random.nextInt(signs.length)],
        )) {
          (final left, final right) => (
            left: left,
            right: right,
            winner: winner(left, right),
          ),
        },
    ];
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer.result',
          output: TableOutput(
            const ['randomizer_rockpaperscissors.winner', 'randomizer.count'],
            [
              for (final winner in const ['left', 'right', 'draw'])
                [
                  _key(winner),
                  '${games.where((game) => game.winner == winner).length}',
                ],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'randomizer_rockpaperscissors.games',
          output: TableOutput(
            [
              'result.number',
              for (final column in const ['left', 'right', 'winner'])
                _key(column),
            ],
            [
              for (final (i, game) in games.indexed)
                [
                  '${i + 1}',
                  _key(game.left),
                  _key(game.right),
                  _key(game.winner),
                ],
            ],
            translatedColumns: const {1, 2, 3},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }

  static String _key(String name) => 'randomizer_rockpaperscissors.$name';

  /// `left`, `right` oder `draw`.
  static String winner(String left, String right) {
    if (left == right) return 'draw';
    return _beats[left]!.contains(right) ? 'left' : 'right';
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerRockpaperscissorsTool());
