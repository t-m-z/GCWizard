/// RSA: p und q aus N: das Tool.
library;

import '../../../domain/primes/primes.dart';
import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaPrimesCalculatorTool extends CalcTool<RsaPrimesCalculatorModel> {
  const RsaPrimesCalculatorTool();

  @override
  ToolDefinition get definition => rsaPrimesCalculatorDefinition;

  @override
  RsaPrimesCalculatorModel create(FieldValues values) => (n: values.text('n'));

  @override
  Future<Result<ToolOutput>> run(
    RsaPrimesCalculatorModel model,
    RunContext ctx,
  ) async {
    final BigInt n;
    switch (rsaNumber(model.n, 'n')) {
      case Ok(:final value):
        n = value;
      case Err(:final error):
        return Err(error);
    }
    if (n < BigInt.two) {
      return const Err(
        AppException('error_rsa_primes_too_small', fields: {'field': 'n'}),
      );
    }
    final factors = await primeFactors(n, ctx);
    if (factors case [final p, final q] when p != q) {
      return Ok(
        SectionsOutput([
          (labelKey: 'rsa.prime_p', output: TextOutput('$p')),
          (labelKey: 'rsa.prime_q', output: TextOutput('$q')),
        ]),
      );
    }
    // Kein N von RSA: trotzdem alle Primfaktoren zeigen.
    return Ok(
      SectionsOutput([
        (
          labelKey: 'rsa_primes_calculator.factors',
          output: TextOutput(factors.join(' ')),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RsaPrimesCalculatorTool());
