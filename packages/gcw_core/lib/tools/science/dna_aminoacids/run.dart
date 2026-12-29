/// Text als Aminosäure-Kürzel: das Tool.
library;

import '../../../domain/dna/dna.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DnaAminoacidsTool extends CodecTool<DnaAminoacidsModel> {
  const DnaAminoacidsTool();

  @override
  ToolDefinition get definition => dnaAminoacidsDefinition;

  @override
  DnaAminoacidsModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(DnaAminoacidsModel model, RunContext ctx) => Ok(
    aminoAcidsOutput(
      writeAminoAcids(model.input, (acid) => acid.symbol.toUpperCase()),
    ),
  );

  @override
  Result<ToolOutput> decode(DnaAminoacidsModel model, RunContext ctx) =>
      Ok(aminoTextOutput(readAminoSymbols(model.input)));
}

ToolEntry createEntry() => const ToolEntry(DnaAminoacidsTool());
