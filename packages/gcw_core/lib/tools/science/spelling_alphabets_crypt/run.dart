/// Buchstabieren mit einer Buchstabiertafel: das Tool.
library;

import '../../../domain/spelling_alphabets/spelling_alphabets.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SpellingAlphabetsCryptTool
    extends CodecTool<SpellingAlphabetsCryptModel> {
  const SpellingAlphabetsCryptTool();

  @override
  ToolDefinition get definition => spellingAlphabetsCryptDefinition;

  @override
  SpellingAlphabetsCryptModel create(FieldValues values) =>
      (input: values.text('input'), alphabet: values.choice('alphabet'));

  @override
  Result<ToolOutput> encode(
    SpellingAlphabetsCryptModel model,
    RunContext ctx,
  ) => Ok(TextOutput(encodeSpelling(model.input, model.alphabet)));

  @override
  Result<ToolOutput> decode(
    SpellingAlphabetsCryptModel model,
    RunContext ctx,
  ) => Ok(TextOutput(decodeSpelling(model.input, model.alphabet)));
}

ToolEntry createEntry() => const ToolEntry(SpellingAlphabetsCryptTool());
