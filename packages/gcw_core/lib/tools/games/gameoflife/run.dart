/// Spiel des Lebens: das Tool.
library;

import 'dart:convert';
import 'dart:math';

import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/cell_grid.dart';
import 'definition.dart';
import 'logic/printer.dart';
import 'logic/rle.dart';
import 'logic/rules.dart';
import 'model.dart';

/// Bis zu dieser Größe steht das Ergebnis auch als Zeilen da.
const _maxText = 100;

final class GameOfLifeTool extends CodecTool<GameOfLifeModel>
    implements HasBoardInput {
  const GameOfLifeTool();

  @override
  ToolDefinition get definition => gameOfLifeDefinition;

  @override
  GameOfLifeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      input: values.text(encode ? 'input' : 'board'),
      file: encode ? null : values.optionalFile('file'),
      width: encode ? 0 : values.integer('width'),
      height: encode ? 0 : values.integer('height'),
      steps: encode ? 0 : values.integer('steps'),
      rules: encode ? '' : values.choice('rules'),
      survive: encode ? '' : values.text('survive'),
      birth: encode ? '' : values.text('birth'),
      edge: encode ? '' : values.choice('edge'),
    );
  }

  @override
  BoardInput boardInput(Map<String, Object?> values) {
    int size(String id) => switch (values[id]) {
      final int size => size.clamp(2, maxLifeSize),
      _ => 12,
    };
    CellGrid read(String text) => _fitted(
      readPattern(text)?.grid ?? CellGrid(0, 0),
      size('width'),
      size('height'),
    );
    return cellInput(read, '${values['board'] ?? ''}');
  }

  /// Die Welt ist nie kleiner als das Muster.
  static CellGrid _fitted(CellGrid grid, int width, int height) =>
      grid.resized(max(grid.width, width), max(grid.height, height));

  @override
  Result<ToolOutput> encode(GameOfLifeModel model, RunContext ctx) {
    if (missingSigns(model.input) case final missing when missing.isNotEmpty) {
      return Err(
        AppException(
          'error_gameoflife_sign',
          fields: {'field': 'input', 'signs': missing.join(' ')},
        ),
      );
    }
    final grid = printerPattern(model.input);
    if (grid == null) return const Err(_tooLarge);
    return Ok(_output(grid, LifeRules('23', '3')));
  }

  static const _tooLarge = AppException(
    'error_gameoflife_size',
    fields: {'max': maxLifeSize},
  );

  @override
  Future<Result<ToolOutput>> decode(
    GameOfLifeModel model,
    RunContext ctx,
  ) async {
    final file = model.file;
    final pattern = readPattern(
      file == null
          ? model.input
          : utf8.decode(file.bytes, allowMalformed: true),
    );
    if (pattern == null) return const Err(_tooLarge);
    final rules = model.rules == 'auto'
        ? pattern.rules ?? LifeRules('23', '3')
        : rulesFor(model.rules, model.survive, model.birth);
    final round = switch (model.edge) {
      'auto' => model.rules.startsWith('inverse_'),
      final edge => edge == 'round',
    };
    var world = _fitted(pattern.grid, model.width, model.height);
    for (var step = 0; step < model.steps; step++) {
      final next = nextStep(world, rules, round: round);
      if (_same(world, next)) break; // Ab hier ändert sich nichts mehr.
      world = next;
      ctx.progress(step + 1, model.steps);
      await ctx.checkpoint();
    }
    return Ok(_output(world, rules));
  }

  static bool _same(CellGrid a, CellGrid b) {
    for (var i = 0; i < a.cells.length; i++) {
      if (a.cells[i] != b.cells[i]) return false;
    }
    return true;
  }

  ToolOutput _output(CellGrid world, LifeRules rules) => SectionsOutput([
    (labelKey: 'gameoflife.alive', output: TextOutput('${world.count}')),
    if (cellScene(world) case final scene?)
      (
        labelKey: 'gameoflife.picture',
        output: SceneOutput(
          [scene],
          name: definition.id,
          display: '',
          large: true,
        ),
      ),
    if (max(world.width, world.height) <= _maxText)
      (labelKey: 'board.text', output: TextOutput(world.text)),
    (labelKey: 'gameoflife.rle', output: TextOutput(writeRle(world, rules))),
  ]);
}

ToolEntry createEntry() => const ToolEntry(GameOfLifeTool());
