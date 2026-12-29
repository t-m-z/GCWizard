/// Bauart von Güterwagen: das Tool.
library;

import '../../../domain/uic/freight.dart';
import '../../../domain/uic/freight_index_letters.dart';
import '../../../domain/uic/vehicle_number.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UicWagoncodeFreightClassificationTool
    extends CalcTool<UicWagoncodeFreightClassificationModel> {
  const UicWagoncodeFreightClassificationTool();

  @override
  ToolDefinition get definition => uicWagoncodeFreightClassificationDefinition;

  @override
  UicWagoncodeFreightClassificationModel create(FieldValues values) =>
      (code: values.text('code'));

  @override
  Result<ToolOutput> run(
    UicWagoncodeFreightClassificationModel model,
    RunContext ctx,
  ) {
    final code = model.code.replaceAll(RegExp(r'[\s-]'), '');
    Err<ToolOutput> error(String key) =>
        Err(AppException(key, fields: const {'field': 'code'}));
    SectionsOutput result(String code, List<List<String>> details) =>
        SectionsOutput([
          (labelKey: 'uic.classification', output: TextOutput(code)),
          (labelKey: 'uic.meaning', output: propertyTable(details)),
        ]);

    if (RegExp(r'^(\d{4}|\d{12})$').hasMatch(code)) {
      final whole = code.length == 12;
      if (whole && '5679'.contains(code[0]))
        return error('error_uic_not_freight');
      final digits = whole ? code.substring(4, 8) : code;
      final letters = freightIndexLetters[digits];
      if (letters == null) return error('error_uic_freight_unknown');
      return Ok(
        result(
          '${freightCategory(digits)}$letters',
          freightProperties(digits, whole ? code.substring(2, 4) : null),
        ),
      );
    }
    if (!RegExp(r'^([EFGHIKLORSTUZ][a-z]*|[a-z]+)$').hasMatch(code))
      return error('error_uic_freight');
    final numbers = freightNumbers(code);
    if (numbers.isEmpty) return error('error_uic_freight_unknown');
    // Ohne Gattung haben die Kennbuchstaben keine eindeutige Bedeutung.
    return Ok(
      code.startsWith(RegExp('[A-Z]'))
          ? result(numbers.join(', '), [
              for (final row in freightProperties(numbers.first))
                if (row.first != 'uic.classification') row,
            ])
          : TableOutput(
              const ['uic.digits', 'uic.classification'],
              [
                for (final number in numbers)
                  [
                    number,
                    '${freightCategory(number)}${freightIndexLetters[number]}',
                  ],
              ],
            ),
    );
  }
}

ToolEntry createEntry() =>
    const ToolEntry(UicWagoncodeFreightClassificationTool());
