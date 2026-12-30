/// Beatnik: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/scrabble/sets.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/esoteric/beatnik.dart';
import 'definition.dart';
import 'model.dart';

final class BeatnikTool extends CodecTool<BeatnikModel> {
  const BeatnikTool();

  @override
  ToolDefinition get definition => beatnikDefinition;

  @override
  BeatnikModel create(FieldValues values) => (
    input: values.text('input'),
    version: values.mode == 'decode' ? values.choice('version') : 'en',
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
    seed: values.mode == 'encode' ? values.integer('seed') : null,
    steps: values.mode == 'decode' && values.flag('steps'),
  );

  @override
  Result<ToolOutput> encode(BeatnikModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final values = generateBeatnik(model.input, SeededRandom(model.seed!));
    return Ok(
      SectionsOutput([
        (labelKey: 'beatnik.values', output: TextOutput(values.join(' '))),
        (
          labelKey: 'program.code',
          output: _words([
            for (final value in values) (value: value, word: ''),
          ]),
        ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(BeatnikModel model, RunContext ctx) async {
    final program = readBeatnik(model.input, scrabbleSets[model.version]!);
    final values = [for (final word in program) word.value];
    final trace = model.steps ? <BeatnikStep>[] : null;
    return runProgram(
      ctx,
      (run) => interpretBeatnik(run, values, model.programInput, trace: trace),
      more: () => [
        if (trace != null && trace.isNotEmpty) ...[
          (labelKey: 'program.code', output: _words(program)),
          (
            labelKey: 'program.first_steps',
            output: TableOutput(
              const [
                'beatnik.word_number',
                'program.command',
                'beatnik.stack_before',
              ],
              [
                for (final (:position, :value, :stack) in trace)
                  ['$position', beatnikName(value), stack],
              ],
            ),
          ),
        ],
      ],
    );
  }

  static TableOutput _words(List<BeatnikWord> words) {
    final names = beatnikNames([for (final word in words) word.value]);
    final hasWords = words.any((word) => word.word.isNotEmpty);
    return TableOutput(
      [if (hasWords) 'beatnik.word', 'beatnik.value', 'program.command'],
      [
        for (final (i, (:value, :word)) in words.indexed)
          [if (hasWords) word, '$value', names[i] ?? '↑'],
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(BeatnikTool());
