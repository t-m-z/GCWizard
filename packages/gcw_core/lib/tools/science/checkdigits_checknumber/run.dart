/// Prüft eine Nummer mit Prüfziffer: ein Lauf für alle Mitglieder; die Abfrage steht im Vertrag (TOOL-013).
library;

import '../../../domain/check_digits/check_digit_member.dart';
import '../../../domain/check_digits/details.dart';
import '../../../domain/check_digits/members.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CheckDigitsCheckNumberTool
    extends CalcTool<CheckDigitsCheckNumberModel> {
  const CheckDigitsCheckNumberTool();

  @override
  ToolDefinition get definition => checkDigitsCheckNumberDefinition;

  @override
  CheckDigitsCheckNumberModel create(FieldValues values) =>
      CheckDigitsCheckNumberModel(
        member: values.member,
        number: normalizeNumber(values.text('number')),
      );

  @override
  Future<Result<ToolOutput>> run(
    CheckDigitsCheckNumberModel model,
    RunContext ctx,
  ) async {
    final number = model.number;
    final kind = checkDigitNumbers[model.member]!;
    if (numberProblem(kind, number) case final problem?) return Err(problem);
    if (kind.isValid(number)) {
      return Ok(
        SectionsOutput([
          _line('checkdigits.correct', kind, number),
          ...await numberDetails(model.member, number, ctx.assets),
        ]),
      );
    }
    final similar = similarNumbers(kind, number);
    return Ok(
      SectionsOutput([
        _line('checkdigits.incorrect', kind, number),
        _line('checkdigits.if_check_digit_wrong', kind, kind.complete(number)),
        if (similar.isNotEmpty)
          (
            labelKey: 'checkdigits.if_other_wrong',
            output: TextOutput(similar.join('\n')),
          ),
      ]),
    );
  }

  static Detail _line(String key, CheckDigitMember kind, String number) =>
      (labelKey: key, output: TextOutput(number, display: kind.format(number)));

  /// Eine Wagennummer lässt sich dort entschlüsseln, auch mit falscher
  /// Prüfziffer.
  @override
  List<OpenToolAction> openActions(
    CheckDigitsCheckNumberModel model,
    ToolOutput output,
  ) => [
    if (model.member == 'uic')
      OpenToolAction('uic_wagoncode', {'number': model.number}),
  ];
}

ToolEntry createEntry() => const ToolEntry(CheckDigitsCheckNumberTool());
