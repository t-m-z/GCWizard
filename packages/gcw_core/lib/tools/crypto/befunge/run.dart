/// Befunge-93: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/source_code.dart';
import '../../../src/tool.dart';
import 'befunge.dart';
import 'definition.dart';
import 'model.dart';

final class BefungeTool extends CodecTool<BefungeModel>
    implements HasCodeSigns {
  const BefungeTool();

  /// Beim Erzeugen steht im selben Feld der Text, den das Programm ausgibt.
  @override
  CodeSigns? codeSigns(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? const CodeSigns(flow: '<>^v?|_#@', compute: r'+-*/%!`:\$gp', io: '&~.,')
      : null;

  @override
  ToolDefinition get definition => befungeDefinition;

  @override
  BefungeModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
    seed: values.mode == 'decode' ? values.integer('seed') : 1,
    steps: values.mode == 'decode' && values.flag('steps'),
  );

  @override
  Result<ToolOutput> encode(BefungeModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final wrong = characterAbove(model.input, 255);
    if (wrong != null) return characterNotPossible(wrong);
    if (model.input.length > befungeTextLimit) {
      return const Err(
        AppException(
          'error_befunge_text',
          fields: {'field': 'input', 'max': befungeTextLimit},
        ),
      );
    }
    return Ok(TextOutput(generateBefunge(model.input)));
  }

  @override
  Future<Result<ToolOutput>> decode(BefungeModel model, RunContext ctx) async {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final field = readBefunge(model.input);
    if (field == null) {
      return const Err(
        AppException('error_befunge_size', fields: {'field': 'input'}),
      );
    }
    final trace = model.steps ? <BefungeStep>[] : null;
    return runProgram(
      ctx,
      (run) => interpretBefunge(
        run,
        field,
        model.programInput,
        SeededRandom(model.seed),
        trace: trace,
      ),
      stepLimit: 2000000,
      more: () => [
        if (trace != null)
          (
            labelKey: 'program.first_steps',
            output: TableOutput(
              const [
                'program.position',
                'program.command',
                'befunge.stack_before',
              ],
              [
                for (final (:x, :y, :command, :stack) in trace)
                  ['$x,$y', command, stack],
              ],
            ),
          ),
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(BefungeTool());
