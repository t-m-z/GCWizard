/// Tridoku-Löser: das Tool.
library;

import '../../../domain/boards/triangle_board.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/board_digits.dart';
import '../_common/board_field.dart';

import 'definition.dart';
import 'logic/triangle_scene.dart';
import 'model.dart';

final class TridokuTool extends CalcTool<TridokuModel>
    implements HasBoardInput {
  const TridokuTool();

  @override
  ToolDefinition get definition => tridokusolverDefinition;

  @override
  TridokuModel create(FieldValues values) =>
      (board: values.text('board'), number: values.integer('number'));

  @override
  BoardInput boardInput(Map<String, Object?> values) =>
      numberBoardInput(tridokuBoard, boardDigits, triangleScene);

  @override
  Future<Result<ToolOutput>> run(TridokuModel model, RunContext ctx) =>
      solveNumberBoard(
        ctx,
        id: definition.id,
        board: tridokuBoard,
        text: model.board,
        number: model.number,
        symbolsOf: onlyDigits,
        scene: triangleScene,
      );
}

ToolEntry createEntry() => const ToolEntry(TridokuTool());
