/// Hash-Verfahren: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../domain/hashes/hashes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HashesTool extends CalcTool<HashesModel> {
  const HashesTool();

  @override
  ToolDefinition get definition => hashesDefinition;

  @override
  HashesModel create(FieldValues values) =>
      HashesModel(member: values.member, input: values.text('input'));

  @override
  Result<ToolOutput> run(HashesModel model, RunContext ctx) =>
      Ok(TextOutput(hashText(model.member, model.input)));
}

ToolEntry createEntry() => const ToolEntry(HashesTool());
