/// Alle Anordnungen von Zeichen: das Tool.
library;

import '../../../domain/combinatorics/combinatorics.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CombinatoricsPermutationTool
    extends CalcTool<CombinatoricsPermutationModel> {
  const CombinatoricsPermutationTool();

  @override
  ToolDefinition get definition => combinatoricsPermutationDefinition;

  @override
  CombinatoricsPermutationModel create(FieldValues values) =>
      (input: values.text('input'), duplicates: values.flag('duplicates'));

  @override
  Result<ToolOutput> run(CombinatoricsPermutationModel model, RunContext ctx) =>
      combinatoricsCharacters(model.input, max: 7).map((characters) {
        final all = permutations(characters, duplicates: model.duplicates);
        return SectionsOutput([
          (labelKey: 'combinatorics.count', output: NumberOutput(all.length)),
          (labelKey: 'combinatorics.result', output: TextOutput(all.join(' '))),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(CombinatoricsPermutationTool());
