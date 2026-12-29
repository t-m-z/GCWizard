/// Zeichen und Wörter zählen: das Tool.
library;

import '../../../domain/text/character_counts.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TextAnalysisTool extends CalcTool<TextAnalysisModel> {
  const TextAnalysisTool();

  @override
  ToolDefinition get definition => textAnalysisDefinition;

  @override
  TextAnalysisModel create(FieldValues values) => (
    input: values.text('input'),
    groups: values.choices('groups').toSet(),
    caseSensitive: values.flag('case_sensitive'),
    grouped: values.flag('grouped'),
    byCount: values.choice('sort') == 'count',
  );

  @override
  Result<ToolOutput> run(TextAnalysisModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final input = model.caseSensitive
        ? model.input
        : toUpperCaseWithSZ(model.input);
    final groups = <CharacterGroup, Map<String, int>>{};
    for (final MapEntry(:key, :value) in countCharacters(input).entries) {
      final group = characterGroup(key);
      if (!model.groups.contains(group.name)) continue;
      (groups[group] ??= {})[key] = value;
    }
    final all = {for (final group in groups.values) ...group};
    final total = _sum(all);
    // Wörter nur aus den gewählten Zeichen, wie sie gezählt wurden.
    final words = countWords(
      [
        for (final rune in input.runes)
          if (all.containsKey(String.fromCharCode(rune)))
            String.fromCharCode(rune),
      ].join(),
    );

    return Ok(
      SectionsOutput([
        (labelKey: 'textanalysis.words', output: NumberOutput(words)),
        (labelKey: 'textanalysis.characters', output: NumberOutput(total)),
        (labelKey: 'textanalysis.distinct', output: NumberOutput(all.length)),
        if (total > 0 && !model.grouped)
          (
            labelKey: 'textanalysis.table',
            output: TableOutput(
              const [
                'textanalysis.character',
                'textanalysis.count',
                'textanalysis.percent',
              ],
              [
                for (final (char, count) in _sorted(all, model.byCount))
                  [visibleCharacter(char), '$count', _percent(count, total)],
              ],
            ),
          ),
        if (model.grouped)
          for (final group in CharacterGroup.values)
            if (groups[group] case final counts?)
              (
                labelKey: 'textanalysis.groups_${group.name}',
                output: TableOutput(
                  const [
                    'textanalysis.character',
                    'textanalysis.count',
                    'textanalysis.percent_group',
                    'textanalysis.percent',
                  ],
                  [
                    for (final (char, count) in _sorted(counts, model.byCount))
                      [
                        visibleCharacter(char),
                        '$count',
                        _percent(count, _sum(counts)),
                        _percent(count, total),
                      ],
                    [
                      'Σ ${counts.length}',
                      '${_sum(counts)}',
                      _percent(1, 1),
                      _percent(_sum(counts), total),
                    ],
                  ],
                ),
              ),
      ]),
    );
  }

  static int _sum(Map<String, int> counts) =>
      counts.values.fold(0, (sum, count) => sum + count);

  static String _percent(int count, int total) =>
      (count / total * 100).toStringAsFixed(2);

  static List<(String, int)> _sorted(Map<String, int> counts, bool byCount) =>
      [for (final MapEntry(:key, :value) in counts.entries) (key, value)]
        ..sort((a, b) {
          final order = byCount ? b.$2.compareTo(a.$2) : 0;
          return order != 0 ? order : a.$1.compareTo(b.$1);
        });
}

ToolEntry createEntry() => const ToolEntry(TextAnalysisTool());
