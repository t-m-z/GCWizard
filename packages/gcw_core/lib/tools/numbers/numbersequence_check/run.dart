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

final class NumberSequenceCheckTool extends CalcTool<NumberSequenceCheckModel> {
  const NumberSequenceCheckTool();

  @override
  ToolDefinition get definition => numberSequenceCheckDefinition;

  @override
  NumberSequenceCheckModel create(FieldValues values) =>
      NumberSequenceCheckModel(
        member: values.member,
        number: values.text('number').trim(),
      );

  @override
  Future<Result<ToolOutput>> run(
    NumberSequenceCheckModel model,
    RunContext ctx,
  ) async {
    final problem = digitsProblem(model.number, 'number');
    if (problem != null) return Err(problem);
    final result = await findInSequence(
      numberSequences[model.member]!,
      BigInt.parse(model.number),
      ctx,
    );
    return switch (result) {
      Ok(value: final position) => Ok(
        SectionsOutput([
          (labelKey: 'numbersequence.found_at', output: NumberOutput(position)),
        ]),
      ),
      Err(:final error) => Err(error),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceCheckTool());
