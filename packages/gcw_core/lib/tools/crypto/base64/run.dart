/// Base64: das Tool. Gleiche Form wie ROT-13 – nur andere Funktionen.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class Base64Tool extends CodecTool<Base64Model> {
  const Base64Tool();

  @override
  ToolDefinition get definition => base64Definition;

  @override
  Base64Model create(FieldValues values) => Base64Model(values.text('input'));

  @override
  Result<ToolOutput> encode(Base64Model model, RunContext ctx) =>
      encodeBase64(model);

  @override
  Result<ToolOutput> decode(Base64Model model, RunContext ctx) =>
      decodeBase64(model);
}

ToolEntry createEntry() => const ToolEntry(Base64Tool());
