/// Zahlenfolgen: eine Rechenstelle für alle Mitglieder (TOOL-013).
///
/// Mitglied, Ganzzahl und Bereich (`index >= 0`) hat der Kern geprüft; hier
/// bleibt nur die Fachlogik.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/sequence_family.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'members.dart';
import 'model.dart';

final class NumberSequenceTool extends CalcTool<NumberSequenceModel> {
  const NumberSequenceTool();

  @override
  ToolDefinition get definition => numberSequencesDefinition;

  @override
  NumberSequenceModel create(FieldValues values) => NumberSequenceModel(
    memberId: values.member,
    // `byName` wandelt die geprüfte Choice-ID in den enum-Wert.
    query: SequenceQuery.values.byName(values.choice('query')),
    index: values.integer('index'),
    value: values.integer('value'),
  );

  @override
  Result<ToolOutput> run(NumberSequenceModel model, RunContext ctx) {
    final sequence = numberSequenceFunctions[model.memberId]!;
    switch (model.query) {
      case SequenceQuery.nth:
        return Ok(NumberOutput(sequence(model.index)));
      case SequenceQuery.find:
        final position = findInSequence(sequence, model.value);
        if (position == null) {
          return const Err(
            AppException(
              'error_value_not_in_sequence',
              fields: {'field': 'value'},
            ),
          );
        }
        return Ok(NumberOutput(position));
    }
  }
}

ToolEntry createEntry() => const ToolEntry(NumberSequenceTool());
