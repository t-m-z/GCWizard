/// Zahlwörter aller Sprachen in einem Text finden: das Tool.
library;

import '../../../domain/numeral_words/numeral_word_search.dart';
import '../../../domain/numeral_words/numeral_words.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumeralWordsIdentifyLanguagesTool
    extends CalcTool<NumeralWordsIdentifyLanguagesModel> {
  const NumeralWordsIdentifyLanguagesTool();

  @override
  ToolDefinition get definition => numeralWordsIdentifyLanguagesDefinition;

  @override
  NumeralWordsIdentifyLanguagesModel create(FieldValues values) =>
      (input: values.text('input'), parts: values.choice('search') == 'parts');

  @override
  Result<ToolOutput> run(
    NumeralWordsIdentifyLanguagesModel model,
    RunContext ctx,
  ) {
    final hits = (model.parts ? findNumeralWordParts : findNumeralWords)(
      model.input,
      numeralWords.keys,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'numeral_words.result',
          output: TextOutput(joinNumeralHits(hits)),
        ),
        if (hits.isNotEmpty)
          (
            labelKey: 'numeral_words.hits',
            output: TableOutput(
              const [
                'numeral_words.number',
                'numeral_words.word',
                'numeral_words.language',
              ],
              [
                for (final (at: _, end: _, :value, :word, :language) in hits)
                  [
                    value,
                    word,
                    language == null ? '' : 'numeral_words.$language',
                  ],
              ],
              translatedColumns: const {2},
              sortTranslated: false,
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(NumeralWordsIdentifyLanguagesTool());
