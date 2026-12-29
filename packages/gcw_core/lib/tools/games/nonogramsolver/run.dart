/// Nonogramm: das Tool.
library;

import 'dart:convert';

import '../../../domain/images/image_file.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/files.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/cell_grid.dart';
import 'definition.dart';
import 'logic/nonogram.dart';
import 'logic/nonogram_scene.dart';
import 'model.dart';

/// Mehr Lösungen werden nicht gesucht.
const _maxSolutions = 100;

/// So viele Versuche dauert die Prüfung höchstens, ob ein Bild eindeutig ist.
const _maxChecks = 2000;

final class NonogramTool extends CodecTool<NonogramModel>
    implements HasBoardInput {
  const NonogramTool();

  @override
  ToolDefinition get definition => nonogramDefinition;

  @override
  NonogramModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      rows: encode ? '' : values.text('rows'),
      columns: encode ? '' : values.text('columns'),
      number: encode ? 1 : values.integer('number'),
      file: encode ? values.optionalFile('file') : null,
      board: encode ? values.text('board') : '',
      width: encode ? values.integer('width') : 0,
      height: encode ? values.integer('height') : 0,
    );
  }

  @override
  BoardInput boardInput(Map<String, Object?> values) {
    int size(String id) => switch (values[id]) {
      final int size => size.clamp(1, maxNonogramSize),
      _ => 10,
    };
    return cellInput(
      (text) => readCells(text).resized(size('width'), size('height')),
      '${values['board'] ?? ''}',
    );
  }

  @override
  Future<Result<ToolOutput>> encode(NonogramModel model, RunContext ctx) async {
    final CellGrid grid;
    if (model.file case final file?) {
      switch (_fromImage(file, model.width, model.height)) {
        case Ok(:final value):
          grid = value;
        case Err(:final error):
          return Err(error);
      }
    } else {
      grid = readCells(model.board).resized(model.width, model.height);
    }
    final hints = hintsOf(grid);

    // Gibt es nur dieses eine Bild zu den Hinweisen?
    var found = 0, checks = 0;
    for (final solution in solveNonogram(hints)) {
      if (solution != null) found++;
      if (found > 1 || ++checks > _maxChecks) break;
      await ctx.checkpoint();
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'nonogramsolver.rows',
          output: TextOutput(writeHints(hints.rows)),
        ),
        (
          labelKey: 'nonogramsolver.columns',
          output: TextOutput(writeHints(hints.columns)),
        ),
        (
          labelKey: 'board.count',
          output: TextOutput(
            found > 1
                ? '≥ 2'
                : checks > _maxChecks
                ? '?'
                : '1',
          ),
        ),
        (labelKey: 'nonogramsolver.picture', output: _picture(grid, hints)),
        (
          labelKey: 'nonogramsolver.json',
          output: TextOutput(
            jsonEncode({'columns': hints.columns, 'rows': hints.rows}),
          ),
        ),
      ]),
    );
  }

  /// Das Bild steht in der Mitte des Rasters.
  static Result<CellGrid> _fromImage(FileValue file, int width, int height) =>
      readImage(file).map((image) {
        final small = darkPixels(image, width, height);
        final left = (width - small.width) ~/ 2,
            top = (height - small.height) ~/ 2;
        final grid = CellGrid(width, height);
        for (final (i, dark) in small.dark.indexed) {
          if (dark) grid.set(left + i % small.width, top + i ~/ small.width);
        }
        return grid;
      });

  @override
  Future<Result<ToolOutput>> decode(NonogramModel model, RunContext ctx) async {
    final Hints hints;
    switch (readHints(model.rows, model.columns)) {
      case Ok(:final value):
        hints = value;
      case Err(:final error):
        return Err(error);
    }
    final found = <CellGrid>[];
    for (final solution in solveNonogram(hints)) {
      if (solution != null) found.add(solution);
      if (found.length == _maxSolutions) break;
      await ctx.checkpoint();
    }
    if (found.isEmpty) {
      return const Err(
        AppException('error_board_unsolvable', fields: {'field': 'rows'}),
      );
    }
    if (model.number > found.length) {
      return Err(
        AppException(
          'error_board_number',
          fields: {'field': 'number', 'count': found.length},
        ),
      );
    }
    final solution = found[model.number - 1];
    return Ok(
      SectionsOutput([
        if (found.length > 1)
          (
            labelKey: 'board.count',
            output: TextOutput(
              found.length == _maxSolutions
                  ? '≥ $_maxSolutions'
                  : '${found.length}',
            ),
          ),
        (labelKey: 'board.solution', output: _picture(solution, hints)),
        (labelKey: 'board.text', output: TextOutput(solution.text)),
      ]),
    );
  }

  ToolOutput _picture(CellGrid grid, Hints hints) => SceneOutput(
    [nonogramScene(grid, hints)],
    name: definition.id,
    display: '',
    large: true,
  );
}

ToolEntry createEntry() => const ToolEntry(NonogramTool());
