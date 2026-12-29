/// Verschleierte Texte aus Urwigo-Cartridges: das Tool.
library;

import '../../../domain/wherigo/urwigo.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UrwigoTextdeobfuscationTool
    extends CodecTool<UrwigoTextdeobfuscationModel> {
  const UrwigoTextdeobfuscationTool();

  @override
  ToolDefinition get definition => urwigoTextdeobfuscationDefinition;

  @override
  UrwigoTextdeobfuscationModel create(FieldValues values) =>
      (dtable: values.text('dtable'), input: values.text('input'));

  @override
  Result<ToolOutput> encode(
    UrwigoTextdeobfuscationModel model,
    RunContext ctx,
  ) {
    final text = obfuscateUrwigo(model.input, model.dtable);
    return text == null
        ? const Err(
            AppException('error_urwigo_character', fields: {'field': 'dtable'}),
          )
        : Ok(TextOutput(text));
  }

  @override
  Result<ToolOutput> decode(
    UrwigoTextdeobfuscationModel model,
    RunContext ctx,
  ) {
    final text = deobfuscateUrwigo(model.input, model.dtable);
    return text == null
        ? const Err(
            AppException('error_urwigo_short', fields: {'field': 'dtable'}),
          )
        : Ok(TextOutput(text));
  }
}

ToolEntry createEntry() => const ToolEntry(UrwigoTextdeobfuscationTool());
