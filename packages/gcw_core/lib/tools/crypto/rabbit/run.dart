/// Rabbit: Stromchiffre: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/byte_cipher.dart';
import 'cipher.dart';
import 'definition.dart';
import 'model.dart';

final class RabbitTool extends CalcTool<RabbitModel> {
  const RabbitTool();

  @override
  ToolDefinition get definition => rabbitDefinition;

  @override
  RabbitModel create(FieldValues values) => byteCipherModel(values, iv: true);

  @override
  Result<ToolOutput> run(RabbitModel model, RunContext ctx) =>
      runByteCipher(model, rabbitKeyStream);
}

ToolEntry createEntry() => const ToolEntry(RabbitTool());
