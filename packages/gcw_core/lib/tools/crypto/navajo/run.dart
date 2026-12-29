/// Navajo-Code: Text mit dem Wörterbuch der Codesprecher: das Tool.
library;

import '../../../domain/navajo/navajo.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NavajoTool extends CodecTool<NavajoModel> {
  const NavajoTool();

  @override
  ToolDefinition get definition => navajoDefinition;

  @override
  NavajoModel create(FieldValues values) => (
    input: values.text('input'),
    words: values.choice('source') == 'dictionary',
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(NavajoModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(NavajoModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(NavajoModel model, {required bool decrypt}) {
    if (!decrypt) {
      return Ok(
        TextOutput(
          encodeNavajo(model.input, words: model.words, seed: model.seed!),
        ),
      );
    }
    final (:text, :ambiguous) = decodeNavajo(model.input, words: model.words);
    if (ambiguous.isEmpty) return Ok(TextOutput(text));
    return Ok(
      SectionsOutput([
        (labelKey: 'navajo.text', output: TextOutput(text)),
        (
          labelKey: 'navajo.ambiguous',
          output: TextOutput(
            [
              for (final MapEntry(:key, :value) in ambiguous.entries)
                '$key = ${value.join(' / ')}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(NavajoTool());
