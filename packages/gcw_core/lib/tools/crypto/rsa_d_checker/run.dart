/// RSA: Passt der Schlüssel d zu p und q: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaDCheckerTool extends CalcTool<RsaDCheckerModel> {
  const RsaDCheckerTool();

  @override
  ToolDefinition get definition => rsaDCheckerDefinition;

  @override
  RsaDCheckerModel create(FieldValues values) => (
    privateKey: values.text('private_key'),
    p: values.text('prime_p'),
    q: values.text('prime_q'),
  );

  @override
  Result<ToolOutput> run(
    RsaDCheckerModel model,
    RunContext ctx,
  ) => rsaPrimes(model.p, model.q).flatMap(
    (primes) => rsaNumber(model.privateKey, 'private_key').map((key) {
      final other = primes.otherKey(key);
      return SectionsOutput([
        (
          labelKey: 'rsa_d_checker.result',
          output: TableOutput(
            const ['rsa_d_checker.check'],
            [
              [other == null ? 'rsa_d_checker.invalid' : 'rsa_d_checker.valid'],
            ],
            translatedColumns: const {0},
          ),
        ),
        if (other != null)
          (labelKey: 'rsa.public_key', output: TextOutput('$other')),
      ]);
    }),
  );
}

ToolEntry createEntry() => const ToolEntry(RsaDCheckerTool());
