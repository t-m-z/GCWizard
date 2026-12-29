/// Chiffrierscheibe der mexikanischen Armee: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class MexicanArmyCipherWheelTool
    extends CodecTool<MexicanArmyCipherWheelModel> {
  const MexicanArmyCipherWheelTool();

  @override
  ToolDefinition get definition => mexicanArmyCipherWheelDefinition;

  @override
  MexicanArmyCipherWheelModel create(FieldValues values) => (
    input: values.text('input'),
    rings: [for (var i = 1; i <= 4; i++) values.integer('ring$i')],
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(
    MexicanArmyCipherWheelModel model,
    RunContext ctx,
  ) => _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(
    MexicanArmyCipherWheelModel model,
    RunContext ctx,
  ) => _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    MexicanArmyCipherWheelModel model, {
    required bool decrypt,
  }) {
    // Ring 1 trägt 1 bis 26, Ring 2 27 bis 52, Ring 3 53 bis 78, Ring 4 79 bis
    // 104. 100 schreibt man 00; 101 bis 104 sind leere Felder.
    final rings = [
      for (final (ring, start) in model.rings.indexed)
        [
          for (var letter = 0; letter < 26; letter++)
            26 * ring + (start - 26 * ring - 1 + letter) % 26 + 1,
        ],
    ];
    List<int> numbers(int letter) => [
      for (final ring in rings)
        if (ring[letter] <= 100) ring[letter],
    ];
    final String text;
    if (decrypt) {
      final digits = model.input.replaceAll(RegExp('[^0-9]'), '');
      final buffer = StringBuffer();
      for (var i = 0; i + 1 < digits.length; i += 2) {
        final code = int.parse(digits.substring(i, i + 2));
        final number = code == 0 ? 100 : code;
        final ring = rings[(number - 1) ~/ 26];
        buffer.write(latinLetters[ring.indexOf(number)]);
      }
      text = '$buffer';
    } else {
      final random = SeededRandom(model.seed!);
      text = [
        for (final char in model.input.toUpperCase().split(''))
          if (char.isNotEmpty && latinLetters.contains(char))
            _pick(numbers(latinLetters.indexOf(char)), random),
      ].join();
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'mexicanarmycipherwheel.text', output: TextOutput(text)),
        (
          labelKey: 'mexicanarmycipherwheel.table',
          output: TextOutput(
            [
              for (var letter = 0; letter < 26; letter++)
                '${latinLetters[letter]} = ${numbers(letter).map(_code).join(' ')}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }

  static String _pick(List<int> numbers, SeededRandom random) =>
      _code(numbers[random.nextInt(numbers.length)]);

  static String _code(int number) => '${number % 100}'.padLeft(2, '0');
}

ToolEntry createEntry() => const ToolEntry(MexicanArmyCipherWheelTool());
