/// Verschleierte Texte aus Earwigo-Cartridges: das Tool.
library;

import '../../../domain/wherigo/earwigo.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EarwigoTextdeobfuscationTool
    extends CodecTool<EarwigoTextdeobfuscationModel> {
  const EarwigoTextdeobfuscationTool();

  @override
  ToolDefinition get definition => earwigoTextdeobfuscationDefinition;

  @override
  EarwigoTextdeobfuscationModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(
    EarwigoTextdeobfuscationModel model,
    RunContext ctx,
  ) => _run(model, obfuscateEarwigo);

  @override
  Result<ToolOutput> decode(
    EarwigoTextdeobfuscationModel model,
    RunContext ctx,
  ) => _run(model, deobfuscateEarwigo);

  static Result<ToolOutput> _run(
    EarwigoTextdeobfuscationModel model,
    String Function(String text, EarwigoMethod method) convert,
  ) => Ok(
    SectionsOutput([
      (
        labelKey: 'earwigo_textdeobfuscation.gsub',
        output: TextOutput(convert(model.input, EarwigoMethod.gsubWig)),
      ),
      (
        labelKey: 'earwigo_textdeobfuscation.wwb',
        output: TextOutput(convert(model.input, EarwigoMethod.wwbDeobf)),
      ),
    ]),
  );
}

ToolEntry createEntry() => const ToolEntry(EarwigoTextdeobfuscationTool());
