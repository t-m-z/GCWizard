/// Rechenstelle für alle Mitglieder; die Abfrage steht im Vertrag (TOOL-013).
library;

import '../../../domain/number_sequences/members.dart';
import '../../../domain/number_sequences/sequence_table.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/sequence_family.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumberSequenceDigitsTool
    extends CalcTool<NumberSequenceDigitsModel> {
  const NumberSequenceDigitsTool();

  @override
  ToolDefinition get definition => numberSequenceDigitsDefinition;

  @override
  NumberSequenceDigitsModel create(FieldValues values) =>
      NumberSequenceDigitsModel(
        member: values.member,
        digits: values.integer('digits'),
      );

  @override
  Future<Result<ToolOutput>> run(
    NumberSequenceDigitsModel model,
    RunContext ctx,
  ) async {
    final result = await sequenceNumbersWithLength(
      numberSequences[model.member]!,
      model.digits,
      ctx,
    );
    return switch (result) {
      Ok(value: final items) => Ok(sequenceTable(items)),
      Err(:final error) => Err(error),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceDigitsTool());
