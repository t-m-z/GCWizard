/// Zahlwörter als Telefontasten: das Tool.
library;

import '../../../domain/phone_keys/phone_words.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class VanityWordsListTool extends CalcTool<VanityWordsListModel> {
  const VanityWordsListTool();

  @override
  ToolDefinition get definition => vanityWordsListDefinition;

  @override
  VanityWordsListModel create(FieldValues values) =>
      (language: values.choice('language'));

  @override
  Result<ToolOutput> run(VanityWordsListModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['phone_keys.digits', 'phone_keys.word', 'phone_keys.value'],
      [
        for (final (word, value) in phoneWords[model.language]!)
          [phoneDigits(word), word, value],
      ],
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(VanityWordsListTool());
