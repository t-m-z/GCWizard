/// RSA: privater Schlüssel d aus e, p und q: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaDCalculatorTool extends CalcTool<RsaDCalculatorModel> {
  const RsaDCalculatorTool();

  @override
  ToolDefinition get definition => rsaDCalculatorDefinition;

  @override
  RsaDCalculatorModel create(FieldValues values) => (
    publicKey: values.text('public_key'),
    p: values.text('prime_p'),
    q: values.text('prime_q'),
  );

  @override
  Result<ToolOutput> run(RsaDCalculatorModel model, RunContext ctx) =>
      rsaPrimes(model.p, model.q)
          .flatMap((primes) => rsaKey(model.publicKey, 'public_key', primes))
          .map((keys) => TextOutput('${keys.other}'));
}

ToolEntry createEntry() => const ToolEntry(RsaDCalculatorTool());
