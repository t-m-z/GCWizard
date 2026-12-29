/// Solitaire: Stromchiffre mit einem Kartenspiel: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'deck.dart';
import 'definition.dart';
import 'model.dart';

final class SolitaireTool extends CodecTool<SolitaireModel> {
  const SolitaireTool();

  @override
  ToolDefinition get definition => solitaireDefinition;

  @override
  SolitaireModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(SolitaireModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(SolitaireModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    SolitaireModel model, {
    required bool decrypt,
  }) {
    var text = _letters(model.input);
    // Zum Verschlüsseln volle Fünfergruppen, wie im Original.
    if (!decrypt) text = text.padRight((text.length / 5).ceil() * 5, 'X');
    final (:stream, :deck) = solitaireStream([
      for (final char in _letters(model.key).split('')) _value(char),
    ], text.length);
    String letter(int value) => latinLetters[(value - 1) % 26];
    final output = [
      for (final (i, char) in text.split('').indexed)
        letter(_value(char) + (decrypt ? -stream[i] : stream[i])),
    ].join();
    return Ok(
      SectionsOutput([
        (
          labelKey: 'solitaire.text',
          output: TextOutput(
            decrypt ? output : insertEveryNthCharacter(output, 5, ' '),
          ),
        ),
        (
          labelKey: 'solitaire.stream',
          output: TextOutput(stream.map(letter).join()),
        ),
        (labelKey: 'solitaire.deck', output: TextOutput(deck.join(', '))),
      ]),
    );
  }

  static String _letters(String text) =>
      text.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');

  static int _value(String char) => latinLetters.indexOf(char) + 1;
}

ToolEntry createEntry() => const ToolEntry(SolitaireTool());
