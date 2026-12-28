/// Affine Chiffre: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class AffineTool extends CodecTool<AffineModel> {
  const AffineTool();

  @override
  ToolDefinition get definition => affineDefinition;

  @override
  AffineModel create(FieldValues values) => AffineModel(
    values.text('input'),
    keyA: int.parse(values.choice('key_a')),
    keyB: values.integer('key_b'),
  );

  @override
  Result<ToolOutput> encode(AffineModel model, RunContext ctx) =>
      Ok(TextOutput(encodeAffine(model)));

  @override
  Result<ToolOutput> decode(AffineModel model, RunContext ctx) =>
      Ok(TextOutput(decodeAffine(model)));
}

ToolEntry createEntry() => const ToolEntry(AffineTool());
