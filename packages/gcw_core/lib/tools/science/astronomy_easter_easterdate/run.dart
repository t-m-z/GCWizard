/// Ostersonntag eines Jahres: das Tool.
library;

import '../../../domain/dates/dates.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EasterDateTool extends CalcTool<EasterDateModel> {
  const EasterDateTool();

  @override
  ToolDefinition get definition => easterDateDefinition;

  @override
  EasterDateModel create(FieldValues values) => (year: values.integer('year'));

  @override
  Result<ToolOutput> run(EasterDateModel model, RunContext ctx) =>
      Ok(TextOutput(formatDate(easterSunday(model.year))));
}

ToolEntry createEntry() => const ToolEntry(EasterDateTool());
