/// RSA: Passt der Schlüssel e zu p und q: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaECheckerTool extends CalcTool<RsaECheckerModel> {
  const RsaECheckerTool();

  @override
  ToolDefinition get definition => rsaECheckerDefinition;

  @override
  RsaECheckerModel create(FieldValues values) => (
    publicKey: values.text('public_key'),
    p: values.text('prime_p'),
    q: values.text('prime_q'),
  );

  @override
  Result<ToolOutput> run(
    RsaECheckerModel model,
    RunContext ctx,
  ) => rsaPrimes(model.p, model.q).flatMap(
    (primes) => rsaNumber(model.publicKey, 'public_key').map((key) {
      final other = primes.otherKey(key);
      return SectionsOutput([
        (
          labelKey: 'rsa_e_checker.result',
          output: TableOutput(
            const ['rsa_e_checker.check'],
            [
              [other == null ? 'rsa_e_checker.invalid' : 'rsa_e_checker.valid'],
            ],
            translatedColumns: const {0},
          ),
        ),
        if (other != null)
          (labelKey: 'rsa.private_key', output: TextOutput('$other')),
      ]);
    }),
  );
}

ToolEntry createEntry() => const ToolEntry(RsaECheckerTool());
