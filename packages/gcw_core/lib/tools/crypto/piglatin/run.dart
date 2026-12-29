/// Pig Latin: Anfang des Worts ans Ende, dazu „ay“: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PigLatinTool extends CodecTool<PigLatinModel> {
  const PigLatinTool();

  @override
  ToolDefinition get definition => pigLatinDefinition;

  @override
  PigLatinModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(PigLatinModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PigLatinModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PigLatinModel model, {required bool decrypt}) {
    if (!decrypt) {
      return Ok(
        TextOutput(
          // `qu` bleibt zusammen. Wörter ohne Vokal bleiben, wie sie sind.
          removeAccents(model.input).replaceAllMapped(
            RegExp(
              r'\b((?:qu|\w)*?)((?:(?<!q)u|[aeio])\w*)',
              caseSensitive: false,
            ),
            (match) {
              final word = '${match[2]}-${match[1]}ay'.toLowerCase();
              return isUpperCase(match[0]![0]) ? _capitalized(word) : word;
            },
          ),
        ),
      );
    }
    return Ok(
      TextOutput(
        model.input.replaceAllMapped(
          RegExp(r'\b(\w+)-(\w*)ay', caseSensitive: false),
          (match) {
            final word = '${match[2]}${match[1]}';
            return isUpperCase(match[1]![0])
                ? _capitalized(word.toLowerCase())
                : word;
          },
        ),
      ),
    );
  }

  static String _capitalized(String word) =>
      word[0].toUpperCase() + word.substring(1);
}

ToolEntry createEntry() => const ToolEntry(PigLatinTool());
