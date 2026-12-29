/// Klopfcode: Polybios-Quadrat mit C und K auf einem Feld: das Tool.
library;

import '../../../domain/letter_square/letter_square.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TapCodeTool extends CodecTool<TapCodeModel> {
  const TapCodeTool();

  @override
  ToolDefinition get definition => tapCodeDefinition;

  @override
  TapCodeModel create(FieldValues values) =>
      (input: values.text('input'), merge: values.choice('merge'));

  @override
  Result<ToolOutput> encode(TapCodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TapCodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(TapCodeModel model, {required bool decrypt}) {
    // K steht auf dem Feld von C, wenn beide sich eines teilen.
    final square = LetterSquare(
      size: 5,
      key: model.merge == 'c_k' ? 'ABK' : '',
      merge: model.merge,
    );
    if (!decrypt) {
      return Ok(
        TextOutput(
          [
            for (final (row, column) in square.positions(
              removeAccents(model.input.toUpperCase()),
            ))
              '${row + 1}${column + 1}',
          ].join(' '),
        ),
      );
    }
    final taps = [
      for (final match in RegExp('[1-5]').allMatches(model.input))
        int.parse(match[0]!) - 1,
    ];
    return Ok(
      TextOutput(
        [
          for (var i = 0; i + 1 < taps.length; i += 2)
            square.at(taps[i], taps[i + 1]),
        ].join(),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TapCodeTool());
