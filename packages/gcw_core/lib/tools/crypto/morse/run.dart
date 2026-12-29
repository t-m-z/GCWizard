/// Morsecode: das Tool.
library;

import '../../../domain/morse/morse.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class MorseTool extends CodecTool<MorseModel> {
  const MorseTool();

  @override
  ToolDefinition get definition => morseDefinition;

  @override
  MorseModel create(FieldValues values) => (
    input: values.text('input'),
    code: MorseCode.values.byName(values.choice('code')),
  );

  @override
  Result<ToolOutput> encode(MorseModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(MorseModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(MorseModel model, {required bool decrypt}) {
    if (!decrypt) {
      final morse = encodeMorse(model.input, model.code);
      // Nur für die Anzeige: Ein Zeilenumbruch darf kein Zeichen zerteilen.
      return Ok(
        TextOutput(
          morse,
          display: morse
              .replaceAll('\u2003', '  ')
              .replaceAllMapped(
                RegExp(r'[^\s|](?=[^\s|])'),
                (match) => '${match[0]}\u2060',
              ),
        ),
      );
    }
    final (:text, :ambiguous) = decodeMorse(model.input, model.code);
    if (ambiguous.isEmpty) return Ok(TextOutput(text));
    return Ok(
      SectionsOutput([
        (labelKey: 'morse.text', output: TextOutput(text)),
        (
          labelKey: 'morse.ambiguous',
          output: TextOutput(
            [
              for (final MapEntry(:key, :value) in ambiguous.entries)
                '${model.code == MorseCode.steinheil ? key.replaceAll('-', '·') : key}'
                    ' = ${value.join(' / ')}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(MorseTool());
