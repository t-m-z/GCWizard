/// Rechenstelle für alle Mitglieder; die Abfrage steht im Vertrag (TOOL-013).
library;

import '../../../domain/number_sequences/members.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/sequence_family.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumberSequenceNthTool extends CalcTool<NumberSequenceNthModel> {
  const NumberSequenceNthTool();

  @override
  ToolDefinition get definition => numberSequenceNthDefinition;

  @override
  NumberSequenceNthModel create(FieldValues values) => NumberSequenceNthModel(
    member: values.member,
    position: values.integer('position'),
  );

  @override
  Future<Result<ToolOutput>> run(
    NumberSequenceNthModel model,
    RunContext ctx,
  ) async {
    final result = await sequenceRange(
      numberSequences[model.member]!,
      model.position,
      model.position,
      ctx,
      fromField: 'position',
    );
    return switch (result) {
      Ok(value: final items) => Ok(TextOutput('${items.single.value}')),
      Err(:final error) => Err(error),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceNthTool());
