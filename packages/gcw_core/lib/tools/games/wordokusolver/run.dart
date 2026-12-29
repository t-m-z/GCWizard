/// Wordoku-Löser: das Tool.
library;

import '../../../domain/boards/number_board.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/board_field.dart';
import '../_common/square_board.dart';
import 'definition.dart';

import 'model.dart';

final class WordokuTool extends CalcTool<WordokuModel>
    implements HasBoardInput {
  const WordokuTool();

  @override
  ToolDefinition get definition => wordokusolverDefinition;

  @override
  WordokuModel create(FieldValues values) => (
    board: values.text('board'),
    letters: values.text('letters'),
    number: values.integer('number'),
  );

  @override
  BoardInput boardInput(Map<String, Object?> values) => numberBoardInput(
    sudokuBoard,
    // Buchstaben, die schon auf dem Brett stehen, gehen vor. Sortiert, damit
    // die Tasten beim Tippen ihren Platz behalten.
    switch (wordokuSymbols(
      '${values['letters'] ?? ''}',
      signsOn('${values['board'] ?? ''}'),
    )) {
      Ok(:final value) => value..sort(),
      Err() => const [],
    },
    squareBoardScene,
  );

  @override
  Future<Result<ToolOutput>> run(WordokuModel model, RunContext ctx) =>
      solveNumberBoard(
        ctx,
        id: definition.id,
        board: sudokuBoard,
        text: model.board,
        number: model.number,
        symbolsOf: (used) => wordokuSymbols(model.letters, used),
        scene: squareBoardScene,
      );
}

ToolEntry createEntry() => const ToolEntry(WordokuTool());
