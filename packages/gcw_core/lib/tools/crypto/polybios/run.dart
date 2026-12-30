/// Polybios-Chiffre: Zeile und Spalte in einem Quadrat: das Tool.
library;

import '../../../domain/letter_square/polybios.dart';
import '../../../domain/letter_square/letter_square.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PolybiosTool extends CodecTool<PolybiosModel> {
  const PolybiosTool();

  @override
  ToolDefinition get definition => polybiosDefinition;

  @override
  PolybiosModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    order: values.choice('order'),
    merge: values.choice('merge'),
    rows: values.text('rows').trim().toUpperCase(),
    columns: values.text('columns').trim().toUpperCase(),
  );

  @override
  Result<ToolOutput> encode(PolybiosModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PolybiosModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PolybiosModel model, {required bool decrypt}) {
    final rows = model.rows;
    final columns = model.columns.isEmpty ? rows : model.columns;
    for (final (field, labels) in [('rows', rows), ('columns', columns)]) {
      if ((labels.length != 5 && labels.length != 6) ||
          labels.length != rows.length ||
          labels.split('').toSet().length != labels.length) {
        return Err(
          AppException('error_polybios_labels', fields: {'field': field}),
        );
      }
    }
    final square = LetterSquare(
      size: rows.length,
      key: model.key,
      order: model.order,
      merge: model.merge,
    );
    final String text;
    if (decrypt) {
      text = readPolybios(model.input, square, rows, columns);
    } else {
      text = [
        for (final (row, column) in square.positions(model.input))
          rows[row] + columns[column],
      ].join(' ');
    }
    return Ok(squareResult(text, square.grid(rows, columns)));
  }
}

ToolEntry createEntry() => const ToolEntry(PolybiosTool());
