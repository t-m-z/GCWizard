/// Zahlwörter in Telefontasten finden: das Tool.
library;

import '../../../domain/phone_keys/phone_words.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class VanityWordsSearchTool extends CalcTool<VanityWordsSearchModel> {
  const VanityWordsSearchTool();

  @override
  ToolDefinition get definition => vanityWordsSearchDefinition;

  @override
  VanityWordsSearchModel create(FieldValues values) =>
      (input: values.text('input'), language: values.choice('language'));

  @override
  Result<ToolOutput> run(VanityWordsSearchModel model, RunContext ctx) {
    final (:found, :ambiguous) = findPhoneWords(model.input, model.language);
    final text = found
        .map(
          (word) => word.word.isEmpty
              ? '.'
              : 'NESW'.contains(word.value) && word.value.isNotEmpty
              ? ' ${word.value} '
              : word.value,
        )
        .join()
        .trim();
    return Ok(
      SectionsOutput([
        (labelKey: 'vanity_words_search.result', output: TextOutput(text)),
        if (found.isNotEmpty)
          (labelKey: 'vanity_words_search.words', output: _table(found)),
        if (ambiguous.isNotEmpty)
          (
            labelKey: 'vanity_words_search.ambiguous',
            output: _table(ambiguous),
          ),
      ]),
    );
  }

  static TableOutput _table(List<PhoneWord> words) => TableOutput(
    const ['phone_keys.digits', 'phone_keys.word', 'phone_keys.value'],
    [
      for (final (:digits, :word, :value) in words)
        [digits, word.isEmpty ? '?' : word, value],
    ],
  );
}

ToolEntry createEntry() => const ToolEntry(VanityWordsSearchTool());
