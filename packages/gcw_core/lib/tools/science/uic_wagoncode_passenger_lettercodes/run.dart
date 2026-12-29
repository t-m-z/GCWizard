/// Buchstaben der Reisezugwagen: das Tool.
library;

import '../../../domain/uic/passenger_letters.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UicWagoncodePassengerLettercodesTool
    extends CalcTool<UicWagoncodePassengerLettercodesModel> {
  const UicWagoncodePassengerLettercodesTool();

  @override
  ToolDefinition get definition => uicWagoncodePassengerLettercodesDefinition;

  @override
  UicWagoncodePassengerLettercodesModel create(FieldValues values) =>
      (country: values.choice('country'), letters: values.text('letters'));

  @override
  Result<ToolOutput> run(
    UicWagoncodePassengerLettercodesModel model,
    RunContext ctx,
  ) {
    final meanings = passengerLetterMeanings(
      model.country,
      model.letters.replaceAll(RegExp(r'\s'), ''),
    );
    if (meanings.isEmpty) {
      return const Err(
        AppException('error_uic_letters', fields: {'field': 'letters'}),
      );
    }
    return Ok(
      TableOutput(
        const ['uic.letters', 'uic.meaning'],
        [
          for (final MapEntry(:key, :value) in meanings.entries) [key, value],
        ],
        translatedColumns: const {1},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() =>
    const ToolEntry(UicWagoncodePassengerLettercodesTool());
