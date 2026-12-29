/// Alle Steine einer Scrabble-Ausgabe: das Tool.
library;

import '../../../domain/scrabble/sets.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ScrabbleoverviewTool extends CalcTool<ScrabbleoverviewModel> {
  const ScrabbleoverviewTool();

  @override
  ToolDefinition get definition => scrabbleoverviewDefinition;

  @override
  ScrabbleoverviewModel create(FieldValues values) =>
      (version: values.choice('version'));

  @override
  Result<ToolOutput> run(ScrabbleoverviewModel model, RunContext ctx) => Ok(
    TableOutput(
      const [
        'scrabbleoverview.letter',
        'scrabbleoverview.value',
        'scrabble.mode_frequency',
      ],
      [
        for (final MapEntry(key: letter, value: (value, frequency))
            in scrabbleSets[model.version]!.tiles.entries)
          [letter == ' ' ? '␣' : letter, '$value', '$frequency'],
      ],
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(ScrabbleoverviewTool());
