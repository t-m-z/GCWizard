/// Sucht fehlende Stellen einer Nummer mit Prüfziffer: ein Lauf für alle Mitglieder; die Abfrage steht im Vertrag (TOOL-013).
library;

import '../../../domain/check_digits/check_digit_member.dart';
import '../../../domain/check_digits/details.dart';
import '../../../domain/check_digits/members.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CheckDigitsCalculateNumberTool
    extends CalcTool<CheckDigitsCalculateNumberModel> {
  const CheckDigitsCalculateNumberTool();

  @override
  ToolDefinition get definition => checkDigitsCalculateNumberDefinition;

  @override
  CheckDigitsCalculateNumberModel create(FieldValues values) =>
      CheckDigitsCalculateNumberModel(
        member: values.member,
        number: normalizeNumber(values.text('number')),
      );

  @override
  Future<Result<ToolOutput>> run(
    CheckDigitsCalculateNumberModel model,
    RunContext ctx,
  ) async {
    final List<String> found;
    switch (findMissing(checkDigitNumbers[model.member]!, model.number)) {
      case Ok(:final value):
        found = value;
      case Err(:final error):
        return Err(error);
    }
    final unknownBank = await _unknownBanks(model.member, found, ctx);
    final all = TextOutput(found.join('\n'));
    if (unknownBank.isEmpty) return Ok(all);
    return Ok(
      SectionsOutput([
        (labelKey: 'result', output: all),
        (
          labelKey: 'checkdigits.iban_banks_unknown',
          output: TextOutput(unknownBank.join('\n')),
        ),
      ]),
    );
  }

  /// Deutsche IBAN, deren Bankleitzahl die Bundesbank nicht kennt.
  Future<List<String>> _unknownBanks(
    String member,
    List<String> numbers,
    RunContext ctx,
  ) async {
    if (member != 'iban' || !numbers.any((n) => n.startsWith('DE'))) return [];
    final banks = await loadGermanBanks(ctx.assets);
    return [
      if (banks != null)
        for (final number in numbers)
          if (number.startsWith('DE') &&
              !banks.containsKey(number.substring(4, 12)))
            number,
    ];
  }
}

ToolEntry createEntry() => const ToolEntry(CheckDigitsCalculateNumberTool());
