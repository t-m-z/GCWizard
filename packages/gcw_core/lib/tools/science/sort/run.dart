/// Zeichen, Wörter oder Zeilen sortieren: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SortTool extends CalcTool<SortModel> {
  const SortTool();

  @override
  ToolDefinition get definition => sortDefinition;

  @override
  SortModel create(FieldValues values) => (
    input: values.text('input'),
    type: values.choice('type'),
    caseSensitive: values.flag('case_sensitive'),
    descending: values.flag('descending'),
    details: values.flag('details'),
  );

  @override
  Result<ToolOutput> run(SortModel model, RunContext ctx) {
    final input = model.caseSensitive ? model.input : model.input.toUpperCase();
    if (input.trim().isEmpty) return const Ok(TextOutput(''));

    List<String> sorted(Iterable<String> parts) {
      final list = parts.toList()..sort();
      return model.descending ? list.reversed.toList() : list;
    }

    List<String> characters(String text) =>
        sorted(text.runes.map(String.fromCharCode));
    // Trennzeichen am Rand ergeben keine leeren Teile.
    Iterable<String> parts(String pattern) =>
        input.split(RegExp(pattern)).where((part) => part.isNotEmpty);

    final (list, separator) = switch (model.type) {
      'words' => (sorted(parts(r'\s+')), ' '),
      'lines' => (sorted(parts(r'[\r\n]+')), '\n'),
      'characters_in_words' => (
        [for (final word in parts(r'\s+')) characters(word).join()],
        '',
      ),
      _ => (characters(input), ''),
    };
    final text = model.type == 'characters_in_words'
        // Leerraum zwischen den Wörtern bleibt, wie er ist.
        ? input.splitMapJoin(
            RegExp(r'\S+'),
            onMatch: (match) => characters(match[0]!).join(),
          )
        : list.join(separator);
    if (!model.details) return Ok(TextOutput(text));
    return Ok(
      SectionsOutput([
        (labelKey: 'sort.result', output: TextOutput(text)),
        (
          labelKey: 'sort.details',
          output: TableOutput(
            const ['sort.number', 'sort.part'],
            [
              for (final (i, part) in list.indexed) ['${i + 1}', part],
            ],
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(SortTool());
