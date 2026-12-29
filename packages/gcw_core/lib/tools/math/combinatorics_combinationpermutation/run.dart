/// Alle Auswahlen von Zeichen in allen Anordnungen: das Tool.
library;

import '../../../domain/combinatorics/combinatorics.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CombinatoricsCombinationPermutationTool
    extends CalcTool<CombinatoricsCombinationPermutationModel> {
  const CombinatoricsCombinationPermutationTool();

  @override
  ToolDefinition get definition =>
      combinatoricsCombinationPermutationDefinition;

  @override
  CombinatoricsCombinationPermutationModel create(FieldValues values) =>
      (input: values.text('input'), duplicates: values.flag('duplicates'));

  @override
  Result<ToolOutput> run(
    CombinatoricsCombinationPermutationModel model,
    RunContext ctx,
  ) => combinatoricsCharacters(model.input, max: 6).map((characters) {
    // „AB“ und „BA“ haben dieselben Anordnungen: ohne Duplikate zählt nur
    // die erste der beiden Auswahlen.
    final seen = <String>{};
    var count = 0;
    final rows = <List<String>>[];
    for (final list in combinations(characters)) {
      if (!model.duplicates && !seen.add(([...list]..sort()).join())) {
        continue;
      }
      final all = permutations(list, duplicates: model.duplicates);
      count += all.length;
      rows.add([list.join(), all.join(' ')]);
    }
    return SectionsOutput([
      (labelKey: 'combinatorics.count', output: NumberOutput(count)),
      (
        labelKey: 'combinatorics.result',
        output: TableOutput(const [
          'combinatorics_combinationpermutation.selection',
          'combinatorics_combinationpermutation.arrangements',
        ], rows),
      ),
    ]);
  });
}

ToolEntry createEntry() =>
    const ToolEntry(CombinatoricsCombinationPermutationTool());
