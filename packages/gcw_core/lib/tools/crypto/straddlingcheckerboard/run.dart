/// Gespreiztes Schachbrett (Straddling Checkerboard): das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'board.dart';
import 'definition.dart';
import 'model.dart';

final class StraddlingCheckerboardTool
    extends CodecTool<StraddlingCheckerboardModel> {
  const StraddlingCheckerboardTool();

  @override
  ToolDefinition get definition => straddlingCheckerboardDefinition;

  @override
  StraddlingCheckerboardModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    digitRow: values.choice('digits') == 'row',
    alphabet: values.text('alphabet'),
    reverse: values.choice('order') == 'za',
    columns: values.text('columns').trim(),
  );

  @override
  Result<ToolOutput> encode(
    StraddlingCheckerboardModel model,
    RunContext ctx,
  ) => _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(
    StraddlingCheckerboardModel model,
    RunContext ctx,
  ) => _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    StraddlingCheckerboardModel model, {
    required bool decrypt,
  }) =>
      Checkerboard.create(
        key: model.key,
        alphabet: model.alphabet,
        columns: model.columns,
        digitRow: model.digitRow,
        reverse: model.reverse,
      ).flatMap(
        (board) =>
            (decrypt
                    ? Ok(board.decode(model.input))
                    : board.encode(model.input))
                .map(
                  (text) => SectionsOutput([
                    (labelKey: 'square.text', output: TextOutput(text)),
                    (
                      labelKey: 'straddlingcheckerboard.grid',
                      output: TextOutput(board.grid),
                    ),
                  ]),
                ),
      );
}

ToolEntry createEntry() => const ToolEntry(StraddlingCheckerboardTool());
