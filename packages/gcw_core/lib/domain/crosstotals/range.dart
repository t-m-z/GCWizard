/// Quersummen aller Zahlen eines Bereichs (ARC-027).
library;

import '../../src/fields.dart';
import '../../src/output.dart';
import '../../src/result.dart';
import '../../src/run_contract.dart';

/// Längster Bereich; mehr dauert zu lange.
const _maxNumbers = 10000000;

/// So viele Treffer zeigt das Ergebnis höchstens.
const _maxShown = 10000;

typedef CrossSumRangeModel = ({int start, int end});

CrossSumRangeModel crossSumRangeModel(FieldValues values) =>
    (start: values.integer('start'), end: values.integer('end'));

/// Quersumme mit dem Vorzeichen der Zahl.
int digitSum(int number) {
  var sum = 0;
  for (var rest = number.abs(); rest > 0; rest ~/= 10) {
    sum += rest % 10;
  }
  return number < 0 ? -sum : sum;
}

/// Quersumme der Quersumme …, bis eine Ziffer bleibt.
int digitalRoot(int number) =>
    number == 0 ? 0 : number.sign * ((number.abs() - 1) % 9 + 1);

/// Alle Zahlen des Bereichs, für die [value] den Wert [expected] ergibt.
Future<Result<ToolOutput>> crossSumsInRange(
  CrossSumRangeModel range,
  int expected,
  int Function(int number) value,
  RunContext ctx,
) async {
  var count = 0;
  final found = <int>[];
  final error = await _forEach(range, ctx, (number) {
    if (value(number) != expected) return;
    count++;
    if (found.length < _maxShown) found.add(number);
  });
  if (error != null) return Err(error);
  return Ok(
    SectionsOutput([
      (labelKey: 'crosssum_range.count', output: NumberOutput(count)),
      if (count > 0)
        (
          labelKey: count > _maxShown
              ? 'crosssum_range.first_numbers'
              : 'crosssum_range.numbers',
          output: TextOutput(found.join('\n')),
        ),
    ]),
  );
}

/// Wie oft jeder Wert von [value] im Bereich vorkommt.
Future<Result<ToolOutput>> crossSumFrequencies(
  CrossSumRangeModel range,
  int Function(int number) value,
  RunContext ctx, {
  required bool byFrequency,
}) async {
  final counts = <int, int>{};
  final error = await _forEach(range, ctx, (number) {
    final key = value(number);
    counts[key] = (counts[key] ?? 0) + 1;
  });
  if (error != null) return Err(error);
  final entries = counts.entries.toList()
    ..sort((a, b) {
      final byCount = byFrequency ? b.value.compareTo(a.value) : 0;
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return Ok(
    TableOutput(
      const ['crosssum_range.cross_sum', 'crosssum_range.frequency'],
      [
        for (final MapEntry(:key, :value) in entries) ['$key', '$value'],
      ],
    ),
  );
}

/// Ruft [visit] für jede Zahl auf; Anfang und Ende dürfen vertauscht sein.
Future<AppException?> _forEach(
  CrossSumRangeModel range,
  RunContext ctx,
  void Function(int number) visit,
) async {
  final (:start, :end) = range.start <= range.end
      ? range
      : (start: range.end, end: range.start);
  if (end - start >= _maxNumbers) {
    return const AppException(
      'error_crosssum_range_length',
      fields: {'field': 'end', 'max': _maxNumbers},
    );
  }
  for (var number = start; number <= end; number++) {
    if ((number - start) % 0x4000 == 0) await ctx.checkpoint();
    visit(number);
  }
  return null;
}
