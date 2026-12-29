/// Die wievielte Primzahl eine Zahl ist: das Tool.
library;

import '../../../domain/primes/primes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PrimesPrimeIndexTool extends CalcTool<PrimesPrimeIndexModel> {
  const PrimesPrimeIndexTool();

  @override
  ToolDefinition get definition => primesPrimeIndexDefinition;

  @override
  PrimesPrimeIndexModel create(FieldValues values) =>
      (number: values.integer('number'));

  @override
  Result<ToolOutput> run(PrimesPrimeIndexModel model, RunContext ctx) {
    final index = primesToMillion.indexOf(model.number);
    return index < 0
        ? const Err(
            AppException('error_primes_not_prime', fields: {'field': 'number'}),
          )
        : Ok(NumberOutput(index + 1));
  }
}

ToolEntry createEntry() => const ToolEntry(PrimesPrimeIndexTool());
