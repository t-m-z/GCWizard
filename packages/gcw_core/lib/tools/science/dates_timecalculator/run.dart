/// Zeitdauern addieren und subtrahieren: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DatesTimeCalculatorTool extends CalcTool<DatesTimeCalculatorModel> {
  const DatesTimeCalculatorTool();

  @override
  ToolDefinition get definition => datesTimeCalculatorDefinition;

  @override
  DatesTimeCalculatorModel create(FieldValues values) => (
    first: values.text('first'),
    second: values.text('second'),
    subtract: values.choice('operation') == 'subtract',
  );

  @override
  Result<ToolOutput> run(DatesTimeCalculatorModel model, RunContext ctx) =>
      _seconds(model.first, 'first').flatMap(
        (first) => _seconds(model.second, 'second').map(
          (second) => TextOutput(
            _format(model.subtract ? first - second : first + second),
          ),
        ),
      );

  /// Sekunden aus `Tage:Stunden:Minuten:Sekunden`. Vorn darf etwas fehlen:
  /// `90:00` sind 90 Minuten. Zu große Teile zählen weiter.
  static Result<int> _seconds(String text, String field) {
    final match = RegExp(r'^\s*([-−]?)\s*(\d{1,9}(?:\s*:\s*\d{1,9}){0,3})\s*$')
        .firstMatch(text);
    if (match == null) {
      return Err(AppException('error_duration', fields: {'field': field}));
    }
    final parts = match[2]!.split(':').map(int.parse).toList().reversed;
    var seconds = 0;
    for (final (i, part) in parts.indexed) {
      seconds += part * const [1, 60, 3600, 86400][i];
    }
    return Ok(match[1]!.isEmpty ? seconds : -seconds);
  }

  /// Dieselbe Form wie die Eingabe, damit man weiterrechnen kann.
  static String _format(int seconds) {
    String two(int n) => '$n'.padLeft(2, '0');
    final rest = seconds.abs();
    return '${seconds < 0 ? '-' : ''}${rest ~/ 86400}:'
        '${two(rest ~/ 3600 % 24)}:${two(rest ~/ 60 % 60)}:${two(rest % 60)}';
  }
}

ToolEntry createEntry() => const ToolEntry(DatesTimeCalculatorTool());
