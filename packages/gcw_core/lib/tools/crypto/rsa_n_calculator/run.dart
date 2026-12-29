/// RSA: N aus p und q: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaNCalculatorTool extends CalcTool<RsaNCalculatorModel> {
  const RsaNCalculatorTool();

  @override
  ToolDefinition get definition => rsaNCalculatorDefinition;

  @override
  RsaNCalculatorModel create(FieldValues values) =>
      (p: values.text('prime_p'), q: values.text('prime_q'));

  @override
  Result<ToolOutput> run(RsaNCalculatorModel model, RunContext ctx) =>
      rsaPrimes(model.p, model.q).map((primes) => TextOutput('${primes.n}'));
}

ToolEntry createEntry() => const ToolEntry(RsaNCalculatorTool());
