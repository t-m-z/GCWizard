/// Buchstabenhäufigkeit eines Textes und einer Sprache: das Tool.
library;

import 'dart:math';

import '../../../domain/text/character_counts.dart';
import '../../../domain/text/letter_frequencies.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TextAnalysisLetterFrequenciesTool
    extends CalcTool<TextAnalysisLetterFrequenciesModel> {
  const TextAnalysisLetterFrequenciesTool();

  @override
  ToolDefinition get definition => textAnalysisLetterFrequenciesDefinition;

  @override
  TextAnalysisLetterFrequenciesModel create(FieldValues values) => (
    input: values.text('input'),
    language: values.choice('language'),
    sort: values.choice('sort'),
  );

  @override
  Result<ToolOutput> run(
    TextAnalysisLetterFrequenciesModel model,
    RunContext ctx,
  ) {
    final column = letterFrequencyLanguages.indexOf(model.language);
    final language = [
      for (final MapEntry(:key, :value) in letterFrequencies.entries)
        if (value[column] > 0) (toUpperCaseWithSZ(key), value[column]),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    final counts = countCharacters(
      toUpperCaseWithSZ(model.input),
    )..removeWhere((char, _) => characterGroup(char) != CharacterGroup.letters);
    final total = counts.values.fold(0, (sum, count) => sum + count);
    final letters = counts.entries.toList()
      ..sort((a, b) {
        final order = model.sort == 'alphabet' ? 0 : b.value.compareTo(a.value);
        return order != 0 ? order : a.key.compareTo(b.key);
      });

    const letter = 'textanalysis_letterfrequencies.letter';
    const count = 'textanalysis_letterfrequencies.count';
    const percent = 'textanalysis_letterfrequencies.percent';
    final languageKey =
        'textanalysis_letterfrequencies.language_${model.language}';
    if (letters.isEmpty) {
      return Ok(
        TableOutput(
          [letter, languageKey],
          [
            for (final (char, value) in language)
              [char, value.toStringAsFixed(3)],
          ],
        ),
      );
    }
    List<String> own(int i) => i < letters.length
        ? [
            letters[i].key,
            '${letters[i].value}',
            (letters[i].value / total * 100).toStringAsFixed(2),
          ]
        : ['', '', ''];
    if (model.sort != 'independent') {
      final known = {for (final (char, value) in language) char: value};
      return Ok(
        TableOutput(
          [letter, count, percent, languageKey],
          [
            for (var i = 0; i < letters.length; i++)
              [...own(i), (known[letters[i].key] ?? 0).toStringAsFixed(2)],
          ],
        ),
      );
    }
    final rows = max(letters.length, language.length);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'textanalysis_letterfrequencies.comparison',
          output: TableOutput(
            [letter, count, percent, languageKey],
            [
              for (var i = 0; i < rows; i++)
                [
                  ...own(i),
                  i < language.length
                      ? '${language[i].$1} ${language[i].$2.toStringAsFixed(2)}'
                      : '',
                ],
            ],
          ),
        ),
        // Zum Einfügen in das Tool „Ersetzen“.
        (
          labelKey: 'textanalysis_letterfrequencies.rules',
          output: TextOutput(
            [
              for (final (i, entry) in letters.indexed)
                if (i < language.length) '${entry.key}=${language[i].$1}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }

  /// Dort lassen sich die Regeln von Hand verbessern.
  @override
  List<OpenToolAction> openActions(
    TextAnalysisLetterFrequenciesModel model,
    ToolOutput output,
  ) => [
    if (output.section('textanalysis_letterfrequencies.rules')
        case final rules?)
      OpenToolAction('substitution', {'input': model.input, 'rules': rules}),
  ];
}

ToolEntry createEntry() => const ToolEntry(TextAnalysisLetterFrequenciesTool());
