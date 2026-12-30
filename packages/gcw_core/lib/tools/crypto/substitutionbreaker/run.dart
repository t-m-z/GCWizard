/// Einfache Ersetzung ohne Schlüssel lösen: das Tool.
library;

import 'dart:typed_data';

import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/substitution/breaker.dart';
import 'definition.dart';
import 'model.dart';
import '../../../domain/substitution/quadgrams.dart';

final class SubstitutionBreakerTool extends CalcTool<SubstitutionBreakerModel> {
  const SubstitutionBreakerTool();

  @override
  ToolDefinition get definition => substitutionBreakerDefinition;

  @override
  SubstitutionBreakerModel create(FieldValues values) =>
      (input: values.text('input'), language: values.choice('language'));

  @override
  Future<Result<ToolOutput>> run(
    SubstitutionBreakerModel model,
    RunContext ctx,
  ) async {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final letters = quadgramLetters[model.language]!;
    final text = [
      for (final char in model.input.toLowerCase().split(''))
        if (letters.contains(char)) letters.indexOf(char),
    ];
    if (text.length < 4) {
      return const Err(
        AppException(
          'error_substitutionbreaker_short',
          fields: {'field': 'input'},
        ),
      );
    }
    final Uint16List quadgrams;
    switch (await loadQuadgrams(model.language, ctx)) {
      case Ok(:final value):
        quadgrams = value;
      case Err(:final error):
        return Err(error);
    }
    final key = await breakSubstitution(text, letters.length, quadgrams, ctx);
    final upper = letters.toUpperCase();
    final plain = {
      for (final (to, from) in key.indexed) ...{
        letters[from]: letters[to],
        upper[from]: upper[to],
      },
    };
    // Was im Text nicht vorkommt, ist geraten und bleibt offen.
    final used = text.toSet();
    return Ok(
      SectionsOutput([
        (
          labelKey: 'substitutionbreaker.text',
          output: TextOutput(
            model.input.split('').map((char) => plain[char] ?? char).join(),
          ),
        ),
        (
          labelKey: 'substitutionbreaker.key',
          output: TextOutput(
            '$upper\n'
            '${key.map((from) => used.contains(from) ? upper[from] : '?').join()}',
          ),
        ),
        // Zum Einfügen in das Tool „Ersetzen“.
        (
          labelKey: 'substitutionbreaker.rules',
          output: TextOutput(
            [
              for (var from = 0; from < letters.length; from++)
                if (used.contains(from))
                  '${upper[from]}=${upper[key.indexOf(from)]}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }

  /// Dort lassen sich die Regeln von Hand verbessern.
  @override
  List<OpenToolAction> openActions(
    SubstitutionBreakerModel model,
    ToolOutput output,
  ) => [
    if (output.section('substitutionbreaker.rules') case final rules?)
      OpenToolAction('substitution', {'input': model.input, 'rules': rules}),
  ];
}

ToolEntry createEntry() => const ToolEntry(SubstitutionBreakerTool());
