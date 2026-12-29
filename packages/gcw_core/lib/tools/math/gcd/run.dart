/// Größter gemeinsamer Teiler: das Tool.
library;

import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GcdTool extends CalcTool<GcdModel> {
  const GcdTool();

  @override
  ToolDefinition get definition => gcdDefinition;

  @override
  GcdModel create(FieldValues values) => (numbers: values.text('numbers'));

  @override
  Result<ToolOutput> run(GcdModel model, RunContext ctx) =>
      wholeNumbers(model.numbers, 'numbers').map(
        (numbers) =>
            TextOutput('${numbers.fold(BigInt.zero, (a, b) => a.gcd(b))}'),
      );
}

ToolEntry createEntry() => const ToolEntry(GcdTool());
