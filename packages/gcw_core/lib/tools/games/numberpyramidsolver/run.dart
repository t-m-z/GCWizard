/// Zahlenpyramide: das Tool.
library;

import 'dart:math';

import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/board_field.dart';
import 'definition.dart';
import 'logic/pyramid.dart';
import 'logic/pyramid_board.dart';
import 'model.dart';

/// So viele Schritte sucht das Tool höchstens; je mehr Reihen, desto länger
/// dauert einer. Bei 20 Reihen sind es auf dem PC etwa acht Sekunden, das bleibt
/// auch auf langsameren Geräten unter der Zeitgrenze.
int pyramidSteps(int rows) => min(2000000, 800000000 ~/ (rows * rows * rows));

final class NumberPyramidTool extends CalcTool<NumberPyramidModel>
    implements HasBoardInput {
  const NumberPyramidTool({this.maxSteps});

  /// Höchstens so viele Schritte statt [pyramidSteps].
  final int? maxSteps;

  @override
  ToolDefinition get definition => numberPyramidDefinition;

  @override
  NumberPyramidModel create(FieldValues values) => (
    rows: values.integer('rows'),
    board: values.text('board'),
    number: values.integer('number'),
  );

  @override
  BoardInput boardInput(Map<String, Object?> values) =>
      pyramidInput(switch (values['rows']) {
        final int rows => rows.clamp(2, maxPyramidRows),
        _ => 3,
      });

  @override
  Future<Result<ToolOutput>> run(
    NumberPyramidModel model,
    RunContext ctx,
  ) async {
    final (:pyramid, :unreadable) = readPyramid(model.board, model.rows);
    if (unreadable != null) {
      return Err(
        AppException(
          'error_numberpyramidsolver_stone',
          fields: {'field': 'board', 'sign': unreadable, 'rows': model.rows},
        ),
      );
    }
    final found = <List<int>>[];
    final maxSteps = this.maxSteps ?? pyramidSteps(model.rows);
    var steps = 0;
    var stopped = false;
    for (final base in pyramidBases(pyramid)) {
      if (base != null) found.add(base);
      if (found.length == maxSolutions) break;
      if (++steps == maxSteps) {
        stopped = true;
        break;
      }
      await ctx.checkpoint();
    }
    if (found.isEmpty) {
      return Err(
        AppException(
          stopped ? 'error_numberpyramidsolver_many' : 'error_board_unsolvable',
          fields: const {'field': 'board'},
        ),
      );
    }
    if (model.number > found.length) {
      return Err(
        AppException(
          stopped ? 'error_numberpyramidsolver_found' : 'error_board_number',
          fields: {'field': 'number', 'count': found.length},
        ),
      );
    }
    final solution = pyramidOver(found[model.number - 1]);
    return Ok(
      boardOutput(
        id: definition.id,
        count: found.length,
        max: maxSolutions,
        text: writePyramid(solution),
        scene: pyramidScene(solution, given: pyramid),
        stoppedKey: stopped ? 'numberpyramidsolver.stopped' : null,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(NumberPyramidTool());
