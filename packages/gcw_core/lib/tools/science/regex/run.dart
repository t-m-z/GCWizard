/// Regulären Ausdruck auf einen Text anwenden: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/effort.dart';
import 'logic/problems.dart';
import 'model.dart';

final class RegexTool extends CalcTool<RegexModel> {
  const RegexTool();

  @override
  ToolDefinition get definition => regexDefinition;

  @override
  RegexModel create(FieldValues values) => (
    input: values.text('input'),
    pattern: values.text('pattern'),
    multiLine: values.flag('multi_line'),
    caseSensitive: values.flag('case_sensitive'),
    unicode: values.flag('unicode'),
    dotAll: values.flag('dot_all'),
  );

  @override
  Future<Result<ToolOutput>> run(RegexModel model, RunContext ctx) async {
    if (model.pattern.isEmpty) return Ok(TextOutput(model.input));
    final RegExp pattern;
    try {
      pattern = RegExp(
        model.pattern,
        multiLine: model.multiLine,
        caseSensitive: model.caseSensitive,
        unicode: model.unicode,
        dotAll: model.dotAll,
      );
    } on FormatException catch (e) {
      final problem = regexProblem(e.message, model.pattern);
      return Err(
        AppException(
          problem ?? 'error_regex_syntax',
          fields: {
            'field': 'pattern',
            if (problem == null) 'reason': e.message,
          },
        ),
      );
    }
    // Die Suche selbst lässt sich nicht abbrechen, darum vorher prüfen.
    if (!await isRegexFeasible(pattern, model.input, pause: ctx.checkpoint)) {
      return const Err(
        AppException('error_regex_too_slow', fields: {'field': 'pattern'}),
      );
    }
    final matches = pattern.allMatches(model.input).toList();
    if (matches.isEmpty) return const Err(AppException('error_regex_no_match'));
    // Hat der Ausdruck Gruppen, zählt nur ihr Inhalt.
    List<String> groups(RegExpMatch match) => [
      for (var i = 1; i <= match.groupCount; i++) match[i] ?? '',
    ];
    final hasGroups = matches.first.groupCount > 0;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'regex.result',
          output: TextOutput(
            matches
                .expand((match) => hasGroups ? groups(match) : [match[0]!])
                .join(),
          ),
        ),
        // Treffer ohne Zeichen, etwa bei `^`, gibt es nichts hervorzuheben.
        if (matches.any((match) => match.end > match.start))
          (
            labelKey: 'regex.marked',
            output: TextOutput.marked(model.input, [
              for (final match in matches) (start: match.start, end: match.end),
            ]),
          ),
        (
          labelKey: 'regex.matches',
          output: TableOutput(
            ['regex.position', 'regex.match', if (hasGroups) 'regex.groups'],
            [
              for (final match in matches)
                [
                  '${match.start + 1}',
                  match[0]!,
                  if (hasGroups) groups(match).join(' | '),
                ],
            ],
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RegexTool());
