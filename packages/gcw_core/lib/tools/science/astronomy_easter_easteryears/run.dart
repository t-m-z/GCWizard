/// Jahre, in denen Ostersonntag auf einen Tag fällt: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EasterYearsTool extends CalcTool<EasterYearsModel> {
  const EasterYearsTool();

  @override
  ToolDefinition get definition => easterYearsDefinition;

  @override
  EasterYearsModel create(FieldValues values) => (
    month: values.choice('month') == 'march' ? 3 : 4,
    day: values.integer('day'),
  );

  @override
  Result<ToolOutput> run(EasterYearsModel model, RunContext ctx) {
    final (:month, :day) = model;
    if (month == 3 ? day < 22 : day > 25) {
      return const Err(
        AppException('error_easter_day', fields: {'field': 'day'}),
      );
    }
    return Ok(
      TextOutput(
        [
          for (var year = 1583; year <= 3042; year++)
            if (easterSunday(year) == DateTime.utc(year, month, day)) year,
        ].join('\n'),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(EasterYearsTool());
