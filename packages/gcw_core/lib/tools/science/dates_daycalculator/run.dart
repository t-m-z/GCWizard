/// Anzahl der Tage zwischen zwei Daten: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DatesDayCalculatorTool extends CalcTool<DatesDayCalculatorModel> {
  const DatesDayCalculatorTool();

  @override
  ToolDefinition get definition => datesDayCalculatorDefinition;

  @override
  DatesDayCalculatorModel create(FieldValues values) => (
    start: values.dateTime('start'),
    end: values.dateTime('end'),
    countStart: values.flag('count_start'),
    countEnd: values.flag('count_end'),
  );

  @override
  Result<ToolOutput> run(DatesDayCalculatorModel model, RunContext ctx) {
    final days = _days(model);
    return Ok(
      TableOutput(
        const ['dates.unit', 'dates.value'],
        [
          ['dates.days', '$days'],
          ['dates.hours', '${days * 24}'],
          ['dates.minutes', '${days * 24 * 60}'],
          ['dates.seconds', '${days * 24 * 60 * 60}'],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    );
  }

  static int _days(DatesDayCalculatorModel model) {
    final difference = daysBetween(model.start, model.end).abs();
    // Derselbe Tag zählt nur einmal, auch wenn er Start und Ende ist.
    if (difference == 0) return model.countStart || model.countEnd ? 1 : 0;
    return difference -
        1 +
        (model.countStart ? 1 : 0) +
        (model.countEnd ? 1 : 0);
  }
}

ToolEntry createEntry() => const ToolEntry(DatesDayCalculatorTool());
