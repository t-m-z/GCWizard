/// Text als DNA oder mRNA: das Tool.
library;

import '../../../domain/dna/dna.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DnaNucleicacidsequenceTool
    extends CodecTool<DnaNucleicacidsequenceModel> {
  const DnaNucleicacidsequenceTool();

  @override
  ToolDefinition get definition => dnaNucleicacidsequenceDefinition;

  @override
  DnaNucleicacidsequenceModel create(FieldValues values) => (
    input: values.text('input'),
    dna: values.mode == 'encode' && values.choice('type') == 'dna',
  );

  @override
  Result<ToolOutput> encode(
    DnaNucleicacidsequenceModel model,
    RunContext ctx,
  ) => Ok(
    aminoAcidsOutput(
      writeAminoAcids(
        model.input,
        (acid) => model.dna
            ? acid.codons.first.replaceAll('U', 'T')
            : acid.codons.first,
      ),
    ),
  );

  @override
  Result<ToolOutput> decode(
    DnaNucleicacidsequenceModel model,
    RunContext ctx,
  ) => Ok(aminoTextOutput(readCodons(model.input)));
}

ToolEntry createEntry() => const ToolEntry(DnaNucleicacidsequenceTool());
