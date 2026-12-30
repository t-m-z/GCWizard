/// Ragbaby-Chiffre: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/rotation/ragbaby.dart';
import 'definition.dart';
import 'model.dart';

final class RagbabyTool extends CodecTool<RagbabyModel> {
  const RagbabyTool();

  @override
  ToolDefinition get definition => ragbabyDefinition;

  @override
  RagbabyModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    alphabet: values.choice('alphabet'),
  );

  @override
  Result<ToolOutput> encode(RagbabyModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(RagbabyModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(RagbabyModel model, {required bool decrypt}) {
    final alphabet = ragbabyAlphabet(model.key, model.alphabet);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'ragbaby.result',
          output: TextOutput(
            ragbaby(
              model.input,
              alphabet,
              merge: model.alphabet == '24',
              decrypt: decrypt,
            ),
          ),
        ),
        (labelKey: 'ragbaby.secret_alphabet', output: TextOutput(alphabet)),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RagbabyTool());
