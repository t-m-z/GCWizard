/// Sudoku-Löser: das Tool.
library;

import '../../../domain/boards/number_board.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/board_digits.dart';
import '../_common/board_field.dart';
import '../_common/square_board.dart';
import 'definition.dart';

import 'model.dart';

final class SudokuTool extends CalcTool<SudokuModel> implements HasBoardInput {
  const SudokuTool();

  @override
  ToolDefinition get definition => sudokusolverDefinition;

  @override
  SudokuModel create(FieldValues values) =>
      (board: values.text('board'), number: values.integer('number'));

  @override
  BoardInput boardInput(Map<String, Object?> values) =>
      numberBoardInput(sudokuBoard, boardDigits, squareBoardScene);

  @override
  Future<Result<ToolOutput>> run(SudokuModel model, RunContext ctx) =>
      solveNumberBoard(
        ctx,
        id: definition.id,
        board: sudokuBoard,
        text: model.board,
        number: model.number,
        symbolsOf: onlyDigits,
        scene: squareBoardScene,
      );
}

ToolEntry createEntry() => const ToolEntry(SudokuTool());
