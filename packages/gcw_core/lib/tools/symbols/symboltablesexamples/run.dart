/// Beispieltext in vielen Symboltabellen: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Ergebnis ist wie bei jeder Symboltabelle der Text; die Symbole dazu zeigt
/// die View der App.
final class SymbolTablesExamplesTool
    extends CalcTool<SymbolTablesExamplesModel> {
  const SymbolTablesExamplesTool();

  @override
  ToolDefinition get definition => symbolTablesExamplesDefinition;

  @override
  SymbolTablesExamplesModel create(FieldValues values) => values.text('input');

  @override
  Result<ToolOutput> run(SymbolTablesExamplesModel model, RunContext ctx) =>
      Ok(TextOutput(model));
}

ToolEntry createEntry() => const ToolEntry(SymbolTablesExamplesTool());
