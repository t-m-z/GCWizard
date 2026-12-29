/// Liste der Aminosäuren: das Tool.
library;

import '../../../domain/dna/dna.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DnaAminoacidsTableTool extends CalcTool<DnaAminoacidsTableModel> {
  const DnaAminoacidsTableTool();

  @override
  ToolDefinition get definition => dnaAminoacidsTableDefinition;

  @override
  DnaAminoacidsTableModel create(FieldValues values) => ();

  @override
  Result<ToolOutput> run(DnaAminoacidsTableModel model, RunContext ctx) => Ok(
    TableOutput(
      const [
        'dna_aminoacids_table.name',
        'dna_aminoacids_table.symbol',
        'dna_aminoacids_table.codons',
      ],
      [
        for (final acid in aminoAcids)
          [
            acid.letter == 'M' ? 'dna_aminoacids_table.start' : acid.nameKey,
            '${acid.symbol} ${acid.letter}',
            _list(acid.codons),
          ],
        [aminoStop, '-', _list(stopCodons)],
      ],
      translatedColumns: const {0},
    ),
  );

  static String _list(List<String> codons) => ([...codons]..sort()).join(' ');
}

ToolEntry createEntry() => const ToolEntry(DnaAminoacidsTableTool());
