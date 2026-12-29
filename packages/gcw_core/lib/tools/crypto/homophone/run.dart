/// Homophone Chiffre: mehrere Zahlen je Buchstabe: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import 'table.dart';

final class HomophoneTool extends CodecTool<HomophoneModel> {
  const HomophoneTool();

  @override
  ToolDefinition get definition => homophoneDefinition;

  @override
  HomophoneModel create(FieldValues values) => (
    input: values.text('input'),
    keyType: values.choice('key_type'),
    alphabet: values.choice('alphabet'),
    rotation: values.integer('rotation'),
    multiplier: values.integer('multiplier'),
    key: values.text('key'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(HomophoneModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(HomophoneModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    HomophoneModel model, {
    required bool decrypt,
  }) => homophoneTable(model).map((table) {
    final String text;
    if (decrypt) {
      text = [
        for (final match in RegExp(r'\d+').allMatches(model.input))
          for (final MapEntry(key: letter, value: numbers) in table.entries)
            if (numbers.contains(int.tryParse(match[0]!))) letter,
      ].join();
    } else {
      final random = SeededRandom(model.seed!);
      text = [
        for (final char in model.input.toUpperCase().split(''))
          if (table[char] case final numbers?)
            _twoDigits(numbers[random.nextInt(numbers.length)]),
      ].join(' ');
    }
    return SectionsOutput([
      (labelKey: 'homophone.text', output: TextOutput(text)),
      (
        labelKey: 'homophone.table',
        output: TextOutput(
          [
            for (final MapEntry(key: letter, value: numbers) in table.entries)
              '$letter = ${numbers.map(_twoDigits).join(' ')}',
          ].join('\n'),
        ),
      ),
    ]);
  });

  static String _twoDigits(int number) => '$number'.padLeft(2, '0');
}

ToolEntry createEntry() => const ToolEntry(HomophoneTool());
