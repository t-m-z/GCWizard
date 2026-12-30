/// Berechnet die Prüfziffer: ein Lauf für alle Mitglieder; die Abfrage steht im Vertrag (TOOL-013).
library;

import '../../../domain/check_digits/check_digit_member.dart';
import '../../../domain/check_digits/members.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CheckDigitsCalculateDigitTool
    extends CalcTool<CheckDigitsCalculateDigitModel> {
  const CheckDigitsCalculateDigitTool();

  @override
  ToolDefinition get definition => checkDigitsCalculateDigitDefinition;

  @override
  CheckDigitsCalculateDigitModel create(FieldValues values) =>
      CheckDigitsCalculateDigitModel(
        member: values.member,
        number: normalizeNumber(values.text('number')),
      );

  @override
  Result<ToolOutput> run(CheckDigitsCalculateDigitModel model, RunContext ctx) {
    final kind = checkDigitNumbers[model.member]!;
    return switch (addCheckDigit(kind, model.number)) {
      Ok(:final value) => Ok(TextOutput(value, display: kind.format(value))),
      Err(:final error) => Err(error),
    };
  }

  @override
  List<OpenToolAction> openActions(
    CheckDigitsCalculateDigitModel model,
    ToolOutput output,
  ) => [
    if (model.member == 'uic')
      OpenToolAction('uic_wagoncode', {'number': output.copy}),
  ];
}

ToolEntry createEntry() => const ToolEntry(CheckDigitsCalculateDigitTool());
