/// Karten ziehen: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerCardsTool extends CalcTool<RandomizerCardsModel> {
  const RandomizerCardsTool();

  @override
  ToolDefinition get definition => randomizerCardsDefinition;

  @override
  RandomizerCardsModel create(FieldValues values) => (
    deck: values.choice('deck'),
    count: values.integer('count'),
    draws: values.integer('draws'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerCardsModel model, RunContext ctx) {
    final deck = SeededRandom(model.seed).shuffle(cardDeck(model.deck));
    final drawn = deck.take(model.count * model.draws).toList();
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer.result',
          output: TableOutput(
            const [
              'randomizer_cards.draw',
              'randomizer_cards.suit',
              'randomizer_cards.value',
            ],
            [
              for (final (i, (suit, value)) in drawn.indexed)
                [
                  '${i ~/ model.count + 1}',
                  suit,
                  'randomizer_cards.value_$value',
                ],
            ],
            translatedColumns: const {2},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'randomizer_cards.remaining',
          output: TextOutput('${deck.length - drawn.length}'),
        ),
      ]),
    );
  }

  /// Farbe und Wert aller Karten, geordnet.
  static List<(String, String)> cardDeck(String name) {
    final deck = [
      for (final suit in const ['♠', '♥', '♦', '♣'])
        for (final value in [
          if (name != 'cards_32')
            for (var i = 2; i < 7; i++) '$i',
          ...const ['7', '8', '9', '10', 'jack', 'queen', 'king', 'ace'],
        ])
          (suit, value),
    ];
    if (name != 'cards_110') return deck;
    const jokers = [('★', 'joker'), ('★', 'joker'), ('★', 'joker')];
    return [...deck, ...jokers, ...deck, ...jokers];
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerCardsTool());
