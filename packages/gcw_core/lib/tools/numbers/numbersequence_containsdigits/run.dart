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

final class NumberSequenceContainsDigitsTool
    extends CalcTool<NumberSequenceContainsDigitsModel> {
  const NumberSequenceContainsDigitsTool();

  @override
  ToolDefinition get definition => numberSequenceContainsDigitsDefinition;

  @override
  NumberSequenceContainsDigitsModel create(FieldValues values) =>
      NumberSequenceContainsDigitsModel(
        member: values.member,
        digits: values.text('digits').trim(),
      );

  @override
  Future<Result<ToolOutput>> run(
    NumberSequenceContainsDigitsModel model,
    RunContext ctx,
  ) async {
    final problem = digitsProblem(model.digits, 'digits');
    if (problem != null) return Err(problem);
    final result = await findDigitsInSequence(
      numberSequences[model.member]!,
      model.digits,
      ctx,
    );
    return switch (result) {
      Ok(value: final hit) => Ok(
        SectionsOutput([
          (
            labelKey: 'numbersequence.found_at',
            output: NumberOutput(hit.position),
          ),
          (
            labelKey: 'numbersequence.starts_at',
            output: NumberOutput(hit.digit),
          ),
          (labelKey: 'numbersequence.number', output: TextOutput(hit.number)),
        ]),
      ),
      Err(:final error) => Err(error),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceContainsDigitsTool());
