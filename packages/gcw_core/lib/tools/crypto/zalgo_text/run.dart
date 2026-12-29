/// Zalgo-Text: jedes Zeichen mit vielen Akzenten überladen: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ZalgoTextTool extends CodecTool<ZalgoTextModel> {
  const ZalgoTextTool();

  @override
  ToolDefinition get definition => zalgoTextDefinition;

  @override
  ZalgoTextModel create(FieldValues values) => (
    input: values.text('input'),
    intensity: values.mode == 'encode' ? values.integer('intensity') : null,
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(ZalgoTextModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(ZalgoTextModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    ZalgoTextModel model, {
    required bool decrypt,
  }) {
    if (decrypt) {
      return Ok(TextOutput(model.input.replaceAll(_marks, '')));
    }
    final random = SeededRandom(model.seed!);
    final out = StringBuffer();
    for (final rune in model.input.runes) {
      out.writeCharCode(rune);
      for (var i = 0; i < model.intensity!; i++) {
        out.writeCharCode(0x300 + random.nextInt(0x70));
      }
    }
    return Ok(TextOutput('$out'));
  }

  /// Alle Unicode-Bereiche für Akzente, die sich an ein Zeichen anhängen.
  static final _marks = RegExp(
    '[\\u0300-\\u036F\\u1AB0-\\u1AFF\\u1DC0-\\u1DFF'
    '\\u20D0-\\u20FF\\u2DE0-\\u2DFF\\uFE20-\\uFE2F]',
  );
}

ToolEntry createEntry() => const ToolEntry(ZalgoTextTool());
