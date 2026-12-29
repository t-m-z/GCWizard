/// RC4: Stromchiffre: das Tool.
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

final class Rc4Tool extends CalcTool<Rc4Model> {
  const Rc4Tool();

  @override
  ToolDefinition get definition => rc4Definition;

  @override
  Rc4Model create(FieldValues values) => byteCipherModel(values);

  @override
  Result<ToolOutput> run(Rc4Model model, RunContext ctx) =>
      runByteCipher(model, rc4KeyStream);
}

ToolEntry createEntry() => const ToolEntry(Rc4Tool());
