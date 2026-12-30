/// Echo-Chiffre: Spiegelung im Kreis: das Tool.
library;

import '../../../domain/rotation/echo.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EchoTool extends CodecTool<EchoModel> {
  const EchoTool();

  @override
  ToolDefinition get definition => echoDefinition;

  @override
  EchoModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(EchoModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(EchoModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(EchoModel model, {required bool decrypt}) =>
      echoCipher(model.input, model.key, decrypt: decrypt).map(TextOutput.new);
}

ToolEntry createEntry() => const ToolEntry(EchoTool());
