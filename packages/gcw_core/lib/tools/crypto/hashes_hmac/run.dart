/// HMAC: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../domain/hashes/hashes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HashesHmacTool extends CalcTool<HashesHmacModel> {
  const HashesHmacTool();

  @override
  ToolDefinition get definition => hashesHmacDefinition;

  @override
  HashesHmacModel create(FieldValues values) => HashesHmacModel(
    member: values.member,
    input: values.text('input'),
    key: values.text('key'),
  );

  @override
  Result<ToolOutput> run(HashesHmacModel model, RunContext ctx) =>
      Ok(TextOutput(hmacText(model.member, model.input, model.key)));
}

ToolEntry createEntry() => const ToolEntry(HashesHmacTool());
