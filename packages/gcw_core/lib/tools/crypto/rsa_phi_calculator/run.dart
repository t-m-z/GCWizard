/// RSA: φ(N) aus p und q: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaPhiCalculatorTool extends CalcTool<RsaPhiCalculatorModel> {
  const RsaPhiCalculatorTool();

  @override
  ToolDefinition get definition => rsaPhiCalculatorDefinition;

  @override
  RsaPhiCalculatorModel create(FieldValues values) =>
      (p: values.text('prime_p'), q: values.text('prime_q'));

  @override
  Result<ToolOutput> run(RsaPhiCalculatorModel model, RunContext ctx) =>
      rsaPrimes(model.p, model.q).map((primes) => TextOutput('${primes.phi}'));
}

ToolEntry createEntry() => const ToolEntry(RsaPhiCalculatorTool());
