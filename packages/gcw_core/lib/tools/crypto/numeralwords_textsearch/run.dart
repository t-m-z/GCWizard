/// Zahlwörter einer Sprache in einem Text finden: das Tool.
library;

import '../../../domain/numeral_words/numeral_word_search.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumeralWordsTextsearchTool
    extends CalcTool<NumeralWordsTextsearchModel> {
  const NumeralWordsTextsearchTool();

  @override
  ToolDefinition get definition => numeralWordsTextsearchDefinition;

  @override
  NumeralWordsTextsearchModel create(FieldValues values) => (
    input: values.text('input'),
    language: values.choice('language'),
    parts: values.choice('search') == 'parts',
    numbers: values.flag('numbers'),
  );

  @override
  Result<ToolOutput> run(NumeralWordsTextsearchModel model, RunContext ctx) {
    final hits = (model.parts ? findNumeralWordParts : findNumeralWords)(
      model.input,
      [model.language],
      numbers: model.numbers,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'numeral_words.result',
          output: TextOutput(joinNumeralHits(hits)),
        ),
        if (hits.isNotEmpty) ...[
          (
            labelKey: 'numeral_words.marked',
            output: TextOutput.marked(model.input, [
              for (final hit in hits) (start: hit.at, end: hit.end),
            ]),
          ),
          (
            labelKey: 'numeral_words.hits',
            output: TableOutput(
              const ['numeral_words.number', 'numeral_words.word'],
              [
                for (final (at: _, end: _, :value, :word, language: _) in hits)
                  [value, word],
              ],
            ),
          ),
        ],
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(NumeralWordsTextsearchTool());
