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

final class IrrationalNumbersNthDecimalTool
    extends CalcTool<IrrationalNumbersNthDecimalModel> {
  const IrrationalNumbersNthDecimalTool();

  @override
  ToolDefinition get definition => irrationalNumbersNthDecimalDefinition;

  @override
  IrrationalNumbersNthDecimalModel create(FieldValues values) =>
      IrrationalNumbersNthDecimalModel(
        member: values.member,
        position: values.integer('position'),
      );

  @override
  Future<Result<ToolOutput>> run(
    IrrationalNumbersNthDecimalModel model,
    RunContext ctx,
  ) async {
    switch (await loadDecimals(irrationalNumbers[model.member]!, ctx)) {
      case Ok(value: final decimals):
        final range = decimalRange(decimals, model.position, 1);
        return switch (range) {
          Ok(:final value) => Ok(TextOutput(value)),
          Err(:final error) => Err(
            AppException(
              error.code,
              fields: {...error.fields, 'field': 'position'},
            ),
          ),
        };
      case Err(:final error):
        return Err(error);
    }
  }
}

ToolEntry createEntry() => const ToolEntry(IrrationalNumbersNthDecimalTool());
