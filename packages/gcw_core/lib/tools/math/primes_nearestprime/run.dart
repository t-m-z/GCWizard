/// Die nächstgelegene Primzahl: das Tool.
library;

import '../../../domain/primes/primes.dart';
import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PrimesNearestPrimeTool extends CalcTool<PrimesNearestPrimeModel> {
  const PrimesNearestPrimeTool();

  @override
  ToolDefinition get definition => primesNearestPrimeDefinition;

  @override
  PrimesNearestPrimeModel create(FieldValues values) =>
      (number: values.text('number'));

  @override
  Future<Result<ToolOutput>> run(
    PrimesNearestPrimeModel model,
    RunContext ctx,
  ) async {
    switch (wholeNumber(model.number, 'number')) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        return Ok(TextOutput((await _nearest(value, ctx)).join(' ')));
    }
  }

  /// Zwei Zahlen, wenn beide Richtungen gleich weit sind.
  static Future<List<BigInt>> _nearest(BigInt number, RunContext ctx) async {
    if (number <= BigInt.two) return [BigInt.two];
    for (var distance = BigInt.zero; ; distance += BigInt.one) {
      await ctx.checkpoint();
      final found = {
        for (final candidate in [number - distance, number + distance])
          if (isPrime(candidate)) candidate,
      };
      if (found.isNotEmpty) return found.toList();
    }
  }
}

ToolEntry createEntry() => const ToolEntry(PrimesNearestPrimeTool());
