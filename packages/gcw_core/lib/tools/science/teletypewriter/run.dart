/// Fernschreiber: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../domain/teletypewriter/codec.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TeletypewriterTool extends CodecTool<TeletypewriterModel> {
  const TeletypewriterTool();

  @override
  ToolDefinition get definition => teletypewriterDefinition;

  @override
  TeletypewriterModel create(FieldValues values) => TeletypewriterModel(
    member: values.member,
    input: values.text('input'),
    binary: values.choice('base') == teletypewriterBinary,
  );

  @override
  Result<ToolOutput> encode(TeletypewriterModel model, RunContext ctx) => Ok(
    TextOutput(
      formatTeletypewriterCodes(
        encodeTeletypewriter(model.input, model.member),
        model.member,
        binary: model.binary,
      ),
    ),
  );

  @override
  Result<ToolOutput> decode(TeletypewriterModel model, RunContext ctx) => Ok(
    TextOutput(
      decodeTeletypewriter(
        parseTeletypewriterCodes(model.input, binary: model.binary),
        model.member,
      ),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(TeletypewriterTool());
