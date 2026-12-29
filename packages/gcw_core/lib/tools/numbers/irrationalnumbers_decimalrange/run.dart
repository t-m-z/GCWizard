/// Rechenstelle für alle Mitglieder (TOOL-013).
library;

import '../../../domain/irrational_numbers/decimals.dart';
import '../../../domain/irrational_numbers/members.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class IrrationalNumbersDecimalRangeTool
    extends CalcTool<IrrationalNumbersDecimalRangeModel> {
  const IrrationalNumbersDecimalRangeTool();

  @override
  ToolDefinition get definition => irrationalNumbersDecimalRangeDefinition;

  @override
  IrrationalNumbersDecimalRangeModel create(FieldValues values) =>
      IrrationalNumbersDecimalRangeModel(
        member: values.member,
        start: values.integer('start'),
        length: values.integer('length'),
      );

  @override
  Future<Result<ToolOutput>> run(
    IrrationalNumbersDecimalRangeModel model,
    RunContext ctx,
  ) async {
    switch (await loadDecimals(irrationalNumbers[model.member]!, ctx)) {
      case Ok(value: final decimals):
        return switch (decimalRange(decimals, model.start, model.length)) {
          Ok(:final value) => Ok(TextOutput(value)),
          Err(:final error) => Err(error),
        };
      case Err(:final error):
        return Err(error);
    }
  }
}

ToolEntry createEntry() => const ToolEntry(IrrationalNumbersDecimalRangeTool());
