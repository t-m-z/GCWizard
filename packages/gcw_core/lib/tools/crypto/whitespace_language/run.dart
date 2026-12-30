/// Whitespace: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import '../../../domain/esoteric/whitespace.dart';

final class WhitespaceLanguageTool extends CodecTool<WhitespaceLanguageModel> {
  const WhitespaceLanguageTool();

  @override
  ToolDefinition get definition => whitespaceLanguageDefinition;

  @override
  WhitespaceLanguageModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
  );

  @override
  Result<ToolOutput> encode(WhitespaceLanguageModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final code = generateWhitespace(model.input);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'whitespace_language.letters',
          output: TextOutput(whitespaceLetters(code, 'stl')),
        ),
        (
          labelKey: 'program.code',
          output: TextOutput(
            code,
            display: code
                .replaceAll(' ', '␣')
                .replaceAll('\t', '→')
                .replaceAll('\n', '↵'),
          ),
        ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(
    WhitespaceLanguageModel model,
    RunContext ctx,
  ) async {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final (:code, :letters) = readWhitespace(model.input);
    if (code.isEmpty) {
      return const Err(
        AppException('error_program_command', fields: {'field': 'input'}),
      );
    }
    return runProgram(
      ctx,
      (run) => interpretWhitespace(run, code, model.programInput),
      stepLimit: 2000000,
      more: () => [
        (
          labelKey: 'whitespace_language.letters',
          output: TextOutput(whitespaceLetters(code, letters)),
        ),
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(WhitespaceLanguageTool());
