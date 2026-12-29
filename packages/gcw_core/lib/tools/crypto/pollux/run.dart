/// Pollux: jedes Morsezeichen wird eine von mehreren Ziffern: das Tool.
library;

import '../../../domain/morse/morse.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PolluxTool extends CodecTool<PolluxModel> {
  const PolluxTool();

  @override
  ToolDefinition get definition => polluxDefinition;

  @override
  PolluxModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(PolluxModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PolluxModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PolluxModel model, {required bool decrypt}) {
    // Die Ziffer ist die Stelle im Schlüssel. Was weder Punkt noch Strich ist,
    // trennt.
    final signs = [
      for (final char in model.key.split('').take(10))
        if (char.isNotEmpty)
          '.·•᛫⦁●∘◦'.contains(char)
              ? '.'
              : '-–—˗−‒―'.contains(char)
              ? '-'
              : ' ',
    ];
    for (final (sign, code) in const [
      ('.', 'error_pollux_dot'),
      ('-', 'error_pollux_dash'),
      (' ', 'error_pollux_space'),
    ]) {
      if (!signs.contains(sign)) {
        return Err(AppException(code, fields: const {'field': 'key'}));
      }
    }
    if (!decrypt) {
      final random = SeededRandom(model.seed!);
      final digits = {
        for (final sign in ['.', '-', ' '])
          sign: [
            for (final (i, value) in signs.indexed)
              if (value == sign) i,
          ],
      };
      return Ok(
        TextOutput(
          insertEveryNthCharacter(
            [
              for (final sign in morseSignals(model.input).split(''))
                if (digits[sign] case final list?)
                  list[random.nextInt(list.length)],
            ].join(),
            5,
            ' ',
          ),
        ),
      );
    }
    final signals = StringBuffer();
    for (final match in RegExp('[0-9]').allMatches(model.input)) {
      final digit = int.parse(match[0]!);
      if (digit >= signs.length) {
        return Err(
          AppException(
            'error_pollux_digit',
            fields: {'field': 'key', 'digit': digit, 'count': digit + 1},
          ),
        );
      }
      signals.write(signs[digit]);
    }
    return Ok(TextOutput(readMorseSignals('$signals')));
  }
}

ToolEntry createEntry() => const ToolEntry(PolluxTool());
