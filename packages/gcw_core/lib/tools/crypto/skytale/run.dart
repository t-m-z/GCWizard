/// Skytale: Text auf einem um einen Stab gewickelten Band: das Tool.
library;

import 'dart:math';

import '../../../domain/transposition/transposition.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SkytaleTool extends CodecTool<SkytaleModel> {
  const SkytaleTool();

  @override
  ToolDefinition get definition => skytaleDefinition;

  @override
  SkytaleModel create(FieldValues values) => (
    input: values.text('input'),
    rows: values.integer('rows'),
    width: values.integer('width'),
    columns: values.integer('columns'),
  );

  @override
  Result<ToolOutput> encode(SkytaleModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(SkytaleModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(SkytaleModel model, {required bool decrypt}) {
    // Weniger Spalten als nötig würden Text abschneiden.
    final needed = (model.input.length / (model.width * model.rows)).ceil();
    return Ok(
      TextOutput(
        (decrypt ? decryptTransposition : encryptTransposition)(
          model.input,
          rows: model.rows,
          columns: max(model.columns, needed),
          width: model.width,
        ),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(SkytaleTool());
