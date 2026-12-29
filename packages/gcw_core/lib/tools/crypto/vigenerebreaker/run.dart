/// Vigenère ohne Schlüssel lösen: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'bigrams.dart';
import 'breaker.dart';
import 'definition.dart';
import 'model.dart';

/// So viele andere Schlüssellängen stehen unter der Lösung.
const _others = 5;

final class VigenereBreakerTool extends CalcTool<VigenereBreakerModel> {
  const VigenereBreakerTool();

  @override
  ToolDefinition get definition => vigenereBreakerDefinition;

  @override
  VigenereBreakerModel create(FieldValues values) => (
    input: values.text('input'),
    variant: values.choice('variant'),
    language: values.choice('language'),
    minLength: values.integer('key_length_min'),
    maxLength: values.integer('key_length_max'),
  );

  @override
  Future<Result<ToolOutput>> run(
    VigenereBreakerModel model,
    RunContext ctx,
  ) async {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    if (model.minLength > model.maxLength) {
      return const Err(
        AppException(
          'error_vigenerebreaker_order',
          fields: {'field': 'key_length_max'},
        ),
      );
    }
    final letters = countLetters(model.input);
    if (letters < 3 || letters < model.minLength) {
      return const Err(
        AppException('error_vigenerebreaker_short', fields: {'field': 'input'}),
      );
    }
    final solutions = await breakVigenere(
      model.input,
      bigrams[model.language]!,
      switch (model.variant) {
        'autokey' => VigenereVariant.autokey,
        'repeat_all' => VigenereVariant.repeatAll,
        _ => VigenereVariant.repeat,
      },
      minLength: model.minLength,
      maxLength: model.maxLength,
      ctx: ctx,
    );
    final best = solutions.first;
    return Ok(
      SectionsOutput([
        (labelKey: 'vigenerebreaker.text', output: TextOutput(best.text)),
        (labelKey: 'vigenerebreaker.key', output: TextOutput(best.key)),
        if (solutions.length > 1)
          (
            labelKey: 'vigenerebreaker.others',
            output: TableOutput(
              const ['vigenerebreaker.key', 'vigenerebreaker.beginning'],
              [
                for (final solution in solutions.skip(1).take(_others))
                  [
                    solution.key,
                    String.fromCharCodes(solution.text.runes.take(20))
                        .replaceAll(RegExp(r'\s+'), ' '),
                  ],
              ],
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(VigenereBreakerTool());
