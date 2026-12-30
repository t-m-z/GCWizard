/// Eingeschlossene Flächen: Löcher in Buchstaben und Ziffern zählen: das Tool.
library;

import '../../../domain/text/enclosed_areas.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EnclosedAreasTool extends CalcTool<EnclosedAreasModel> {
  const EnclosedAreasTool();

  @override
  ToolDefinition get definition => enclosedAreasDefinition;

  @override
  EnclosedAreasModel create(FieldValues values) => (
    input: values.text('input'),
    closedFour: values.flag('closed_four'),
    onlyDigits: values.flag('only_digits'),
  );

  @override
  Result<ToolOutput> run(EnclosedAreasModel model, RunContext ctx) => Ok(
    TextOutput(
      [
        for (final block in model.input.split(
          RegExp(model.onlyDigits ? '[^0-9]+' : r'\s+'),
        ))
          if (block.isNotEmpty)
            enclosedAreas(block, closedFour: model.closedFour),
      ].join(' '),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(EnclosedAreasTool());
