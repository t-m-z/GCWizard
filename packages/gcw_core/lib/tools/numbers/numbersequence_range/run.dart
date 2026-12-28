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

final class NumberSequenceRangeTool extends CalcTool<NumberSequenceRangeModel> {
  const NumberSequenceRangeTool();

  @override
  ToolDefinition get definition => numberSequenceRangeDefinition;

  @override
  NumberSequenceRangeModel create(FieldValues values) =>
      NumberSequenceRangeModel(
        member: values.member,
        from: values.integer('from'),
        to: values.integer('to'),
      );

  @override
  Future<Result<ToolOutput>> run(
    NumberSequenceRangeModel model,
    RunContext ctx,
  ) async {
    final result = await sequenceRange(
      numberSequences[model.member]!,
      model.from,
      model.to,
      ctx,
    );
    return switch (result) {
      Ok(value: final items) => Ok(sequenceTable(items)),
      Err(:final error) => Err(error),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceRangeTool());
