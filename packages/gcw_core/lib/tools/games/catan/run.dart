/// Zahlenchips aus „Die Siedler von Catan“: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Buchstabe auf der Rückseite → Zahl auf der Vorderseite.
const _base = {
  'A': 5,
  'B': 2,
  'C': 6,
  'D': 3,
  'E': 8,
  'F': 10,
  'G': 9,
  'H': 12,
  'I': 11,
  'J': 4,
  'K': 8,
  'L': 10,
  'M': 9,
  'N': 4,
  'O': 5,
  'P': 6,
  'Q': 3,
  'R': 11,
};

/// Erweiterung für fünf und sechs Spieler. Die letzten Chips heißen Za, Zb, Zc.
const _expansion = {
  'A': 2,
  'B': 5,
  'C': 4,
  'D': 6,
  'E': 3,
  'F': 9,
  'G': 8,
  'H': 11,
  'I': 11,
  'J': 10,
  'K': 6,
  'L': 3,
  'M': 8,
  'N': 4,
  'O': 8,
  'P': 10,
  'Q': 11,
  'R': 12,
  'S': 10,
  'T': 5,
  'U': 4,
  'V': 9,
  'W': 5,
  'X': 9,
  'Y': 12,
  'ZA': 3,
  'ZB': 2,
  'ZC': 6,
};

final class CatanTool extends CalcTool<CatanModel> {
  const CatanTool();

  @override
  ToolDefinition get definition => catanDefinition;

  @override
  CatanModel create(FieldValues values) => (
    input: values.text('input'),
    expansion: values.choice('game') == 'expansion',
  );

  @override
  Result<ToolOutput> run(CatanModel model, RunContext ctx) {
    final tokens = model.expansion ? _expansion : _base;
    return Ok(
      TextOutput(
        [
          for (final match in RegExp(
            model.expansion ? 'Z[ABC]|[A-Y]' : '[A-R]',
          ).allMatches(model.input.toUpperCase()))
            tokens[match[0]],
        ].join(' '),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CatanTool());
