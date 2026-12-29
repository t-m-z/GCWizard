/// Text und Tastenfolgen alter Telefone: das Tool.
library;

import '../../../domain/phone_keys/phone_keys.dart';
import '../../../domain/phone_keys/phone_models.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class VanityMultitapTool extends CodecTool<VanityMultitapModel> {
  const VanityMultitapTool();

  @override
  ToolDefinition get definition => vanityMultitapDefinition;

  @override
  VanityMultitapModel create(FieldValues values) => (
    input: values.text('input'),
    model: phoneModels[values.choice('model')]!,
  );

  @override
  Result<ToolOutput> encode(VanityMultitapModel model, RunContext ctx) =>
      Ok(_output(encodePhoneKeys(model.input, model.model), model.model));

  @override
  Result<ToolOutput> decode(VanityMultitapModel model, RunContext ctx) =>
      Ok(_output(decodePhoneKeys(model.input, model.model), model.model));

  /// Der Modus zählt nur, wenn das Telefon mehrere hat.
  static ToolOutput _output(PhoneText result, PhoneModel model) =>
      model.keys.length == 1
      ? TextOutput(result.text)
      : SectionsOutput([
          (labelKey: 'vanity_multitap.result', output: TextOutput(result.text)),
          (labelKey: 'vanity_multitap.mode', output: TextOutput(result.mode)),
        ]);
}

ToolEntry createEntry() => const ToolEntry(VanityMultitapTool());
