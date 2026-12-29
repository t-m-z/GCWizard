/// Eine Buchstabiertafel als Liste: das Tool.
library;

import '../../../domain/spelling_alphabets/spelling_alphabets.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SpellingAlphabetsListTool
    extends CalcTool<SpellingAlphabetsListModel> {
  const SpellingAlphabetsListTool();

  @override
  ToolDefinition get definition => spellingAlphabetsListDefinition;

  @override
  SpellingAlphabetsListModel create(FieldValues values) =>
      (alphabet: values.choice('alphabet'));

  @override
  Result<ToolOutput> run(SpellingAlphabetsListModel model, RunContext ctx) =>
      Ok(
        TableOutput(
          const ['spelling_alphabets.letter', 'spelling_alphabets.word'],
          [
            for (final (letter, word) in spellingAlphabets[model.alphabet]!)
              [letter, word],
          ],
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(SpellingAlphabetsListTool());
