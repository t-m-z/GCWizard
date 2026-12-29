/// Base-Kodierungen: das Tool, ein Lauf für alle Mitglieder.
library;

import 'dart:convert';

import '../../../domain/base/base.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BaseTool extends CodecTool<BaseModel> {
  const BaseTool();

  @override
  ToolDefinition get definition => baseDefinition;

  @override
  BaseModel create(FieldValues values) =>
      BaseModel(member: values.member, input: values.text('input'));

  @override
  Result<ToolOutput> encode(BaseModel model, RunContext ctx) {
    final bytes = utf8.encode(model.input);
    return _text(switch (model.member) {
      'base16' => Ok(encodeBase16(bytes)),
      'base32' => Ok(encodeBase32(bytes)),
      'base58' => encodeBase58(model.input),
      'base85' => Ok(encodeBase85(bytes)),
      'base91' => Ok(encodeBase91(bytes)),
      'base122' => Ok(encodeBase122(bytes)),
      _ => throw StateError(model.member),
    });
  }

  @override
  Result<ToolOutput> decode(BaseModel model, RunContext ctx) {
    final input = model.input;
    return switch (model.member) {
      'base16' => decodedOutput(decodeBase16(input)),
      'base32' => decodedOutput(decodeBase32(input)),
      'base58' => _text(decodeBase58(input)),
      'base85' => decodedOutput(decodeBase85(input)),
      'base91' => decodedOutput(Ok(decodeBase91(input))),
      'base122' => decodedOutput(decodeBase122(input)),
      _ => throw StateError(model.member),
    };
  }
}

Result<ToolOutput> _text(Result<String> result) => switch (result) {
  Err(:final error) => Err(error),
  Ok(:final value) => Ok(TextOutput(value)),
};

ToolEntry createEntry() => const ToolEntry(BaseTool());
