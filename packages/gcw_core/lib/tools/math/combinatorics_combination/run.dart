/// Alle Auswahlen von Zeichen: das Tool.
library;

import '../../../domain/combinatorics/combinatorics.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CombinatoricsCombinationTool
    extends CalcTool<CombinatoricsCombinationModel> {
  const CombinatoricsCombinationTool();

  @override
  ToolDefinition get definition => combinatoricsCombinationDefinition;

  @override
  CombinatoricsCombinationModel create(FieldValues values) =>
      (input: values.text('input'), duplicates: values.flag('duplicates'));

  @override
  Result<ToolOutput> run(CombinatoricsCombinationModel model, RunContext ctx) =>
      combinatoricsCharacters(model.input, max: 12).map((characters) {
        final found = combinations(characters).map((list) => list.join());
        final all = model.duplicates ? found.toList() : found.toSet().toList();
        return SectionsOutput([
          (labelKey: 'combinatorics.count', output: NumberOutput(all.length)),
          (labelKey: 'combinatorics.result', output: TextOutput(all.join(' '))),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(CombinatoricsCombinationTool());
