/// Zerlegung in Primfaktoren: das Tool.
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

final class PrimesIntegerFactorizationTool
    extends CalcTool<PrimesIntegerFactorizationModel> {
  const PrimesIntegerFactorizationTool();

  @override
  ToolDefinition get definition => primesIntegerFactorizationDefinition;

  @override
  PrimesIntegerFactorizationModel create(FieldValues values) =>
      (number: values.text('number'));

  @override
  Future<Result<ToolOutput>> run(
    PrimesIntegerFactorizationModel model,
    RunContext ctx,
  ) async {
    switch (wholeNumber(model.number, 'number', min: BigInt.one)) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        // Die 1 hat keine Primfaktoren; wie die alte App steht sie dann selbst da.
        final factors = value == BigInt.one
            ? [value]
            : await primeFactors(value, ctx);
        return Ok(
          SectionsOutput([
            (
              labelKey: 'primes_integerfactorization.factors',
              output: TextOutput(factors.join(' ')),
            ),
            (
              labelKey: 'primes_integerfactorization.product',
              output: TextOutput(_product(factors)),
            ),
          ]),
        );
    }
  }

  /// `2 2 3` → `2^2 · 3`.
  static String _product(List<BigInt> factors) {
    final counts = <BigInt, int>{};
    for (final factor in factors) {
      counts[factor] = (counts[factor] ?? 0) + 1;
    }
    return [
      for (final MapEntry(key: factor, value: count) in counts.entries)
        count == 1 ? '$factor' : '$factor^$count',
    ].join(' · ');
  }
}

ToolEntry createEntry() => const ToolEntry(PrimesIntegerFactorizationTool());
