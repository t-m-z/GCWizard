/// Die n-te Primzahl: das Tool.
library;

import '../../../domain/primes/primes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PrimesNthPrimeTool extends CalcTool<PrimesNthPrimeModel> {
  const PrimesNthPrimeTool();

  @override
  ToolDefinition get definition => primesNthPrimeDefinition;

  @override
  PrimesNthPrimeModel create(FieldValues values) =>
      (position: values.integer('position'));

  @override
  Result<ToolOutput> run(PrimesNthPrimeModel model, RunContext ctx) =>
      Ok(NumberOutput(primesToMillion[model.position - 1]));
}

ToolEntry createEntry() => const ToolEntry(PrimesNthPrimeTool());
