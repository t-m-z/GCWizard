/// Kleinstes gemeinsames Vielfaches: das Tool.
library;

import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class LcmTool extends CalcTool<LcmModel> {
  const LcmTool();

  @override
  ToolDefinition get definition => lcmDefinition;

  @override
  LcmModel create(FieldValues values) => (numbers: values.text('numbers'));

  @override
  Result<ToolOutput> run(LcmModel model, RunContext ctx) => wholeNumbers(
    model.numbers,
    'numbers',
  ).map((numbers) => TextOutput('${numbers.fold(BigInt.one, _lcm)}'));

  /// Immer positiv; mit einer 0 ist das Ergebnis 0.
  static BigInt _lcm(BigInt a, BigInt b) => a == BigInt.zero || b == BigInt.zero
      ? BigInt.zero
      : (a ~/ a.gcd(b) * b).abs();
}

ToolEntry createEntry() => const ToolEntry(LcmTool());
