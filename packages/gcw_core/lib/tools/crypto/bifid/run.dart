/// Bifid-Chiffre: Quadrat mit Transposition: das Tool.
library;

import '../../../domain/letter_square/letter_square.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BifidTool extends CodecTool<BifidModel> {
  const BifidTool();

  @override
  ToolDefinition get definition => bifidDefinition;

  @override
  BifidModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    order: values.choice('order'),
    size: int.parse(values.choice('size')),
    merge: values.choice('merge'),
  );

  @override
  Result<ToolOutput> encode(BifidModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(BifidModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(BifidModel model, {required bool decrypt}) {
    final square = LetterSquare(
      size: model.size,
      key: model.key,
      order: model.order,
      merge: model.merge,
    );
    final positions = square.positions(model.input);
    final n = positions.length;
    // Verschlüsseln: erst alle Zeilen, dann alle Spalten, daraus neue Paare.
    final digits = decrypt
        ? [
            for (final (row, column) in positions) ...[row, column],
          ]
        : [
            for (final (row, _) in positions) row,
            for (final (_, column) in positions) column,
          ];
    final text = [
      for (var i = 0; i < n; i++)
        decrypt
            ? square.at(digits[i], digits[n + i])
            : square.at(digits[2 * i], digits[2 * i + 1]),
    ].join();
    final labels = '123456'.substring(0, model.size);
    return Ok(squareResult(text, square.grid(labels, labels)));
  }
}

ToolEntry createEntry() => const ToolEntry(BifidTool());
