/// Hill-Chiffre: Buchstabengruppen mal Schlüsselmatrix: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'matrix.dart';
import 'model.dart';

final class HillTool extends CodecTool<HillModel> {
  const HillTool();

  @override
  ToolDefinition get definition => hillDefinition;

  @override
  HillModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    size: values.integer('size'),
    alphabet: values.text('alphabet').toUpperCase().split('').toSet().join(),
    fill: values.text('fill').toUpperCase(),
  );

  @override
  Result<ToolOutput> encode(HillModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(HillModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(HillModel model, {required bool decrypt}) {
    final (:input, :key, :size, :alphabet, :fill) = model;
    if (alphabet.length < 2) return _error('error_hill_alphabet', 'alphabet');
    final keyMatrix = hillMatrix(key, size, alphabet);
    if (keyMatrix == null) return _error('error_hill_key_empty', 'key');
    final inverse = invertMatrix(keyMatrix, alphabet.length);
    if (decrypt && inverse == null) return _error('error_hill_key', 'key');
    final text = hill(
      input,
      decrypt ? inverse! : keyMatrix,
      alphabet,
      fill: fill,
    );
    if (text == null) return _error('error_hill_fill', 'fill');
    return Ok(
      SectionsOutput([
        (
          labelKey: inverse == null ? 'hill.text_one_way' : 'hill.text',
          output: TextOutput(text),
        ),
        (
          labelKey: 'hill.matrix',
          output: TextOutput(
            [
              for (final row in keyMatrix)
                [for (final value in row) '$value'.padLeft(2)].join(' '),
            ].join('\n'),
          ),
        ),
        (
          labelKey: 'hill.values',
          output: TextOutput(
            [for (final (i, char) in alphabet.split('').indexed) '$char=$i']
                .join(' '),
          ),
        ),
      ]),
    );
  }

  static Err<ToolOutput> _error(String code, String field) =>
      Err(AppException(code, fields: {'field': field}));
}

ToolEntry createEntry() => const ToolEntry(HillTool());
