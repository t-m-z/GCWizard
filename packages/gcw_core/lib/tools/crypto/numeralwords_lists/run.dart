/// Zahlwörter einer Sprache: das Tool.
library;

import '../../../domain/numeral_words/numeral_words.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumeralWordsListsTool extends CalcTool<NumeralWordsListsModel> {
  const NumeralWordsListsTool();

  @override
  ToolDefinition get definition => numeralWordsListsDefinition;

  @override
  NumeralWordsListsModel create(FieldValues values) =>
      (language: values.choice('language'));

  @override
  Result<ToolOutput> run(NumeralWordsListsModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['numeral_words.number', 'numeral_words.word'],
      [
        for (final (word, value) in numeralWords[model.language]!)
          if (int.tryParse(value) != null) [value, word],
      ],
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(NumeralWordsListsTool());
