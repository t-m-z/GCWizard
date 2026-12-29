/// Ist eine Zahl prim: das Tool.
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

final class PrimesIsPrimeTool extends CalcTool<PrimesIsPrimeModel> {
  const PrimesIsPrimeTool();

  @override
  ToolDefinition get definition => primesIsPrimeDefinition;

  @override
  PrimesIsPrimeModel create(FieldValues values) =>
      (number: values.text('number'));

  @override
  Result<ToolOutput> run(
    PrimesIsPrimeModel model,
    RunContext ctx,
  ) => wholeNumber(model.number, 'number').map(
    (number) => TableOutput(
      const ['primes_isprime.result'],
      [
        [isPrime(number) ? 'primes_isprime.prime' : 'primes_isprime.not_prime'],
      ],
      translatedColumns: const {0},
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(PrimesIsPrimeTool());
