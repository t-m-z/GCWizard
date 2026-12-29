/// Wörter in einem Buchstabengitter suchen: das Tool.
library;

import 'logic/word_grid.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Größere Gitter erscheinen nur als Text.
const _maxDrawn = 10000;

const _paper = 0xFFFFFFFF, _ink = 0xFF000000;
const _colors = {
  SearchDirection.horizontal: 0xFFC62828,
  SearchDirection.vertical: 0xFF2E7D32,
  SearchDirection.diagonal: 0xFF1565C0,
};

final class WordSearchTool extends CalcTool<WordSearchModel> {
  const WordSearchTool();

  @override
  ToolDefinition get definition => wordSearchDefinition;

  @override
  WordSearchModel create(FieldValues values) => (
    grid: WordGrid.parse(values.text('grid')),
    words: values
        .text('words')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(),
    directions: {
      for (final direction in SearchDirection.values)
        if (values.flag(direction.name)) direction,
    },
    reverse: values.flag('reverse'),
    gaps: GapMode.values.byName(values.choice('gaps')),
  );

  @override
  Result<ToolOutput> run(WordSearchModel model, RunContext ctx) {
    final grid = model.grid;
    if (grid.height == 0) return const Ok(TextOutput(''));
    final marks = grid.search(
      model.words,
      model.directions,
      reverse: model.reverse,
    );
    final rest = grid.without(marks).closeGaps(model.gaps);
    return Ok(
      SectionsOutput([
        if (grid.width * grid.height <= _maxDrawn)
          (
            labelKey: 'word_search.found',
            output: SceneOutput(
              [_draw(grid, marks)],
              name: 'word_search',
              large: true,
              display: '$grid',
            ),
          ),
        (labelKey: 'word_search.rest', output: TextOutput('$rest')),
      ]),
    );
  }

  static PainterScene _draw(WordGrid grid, List<List<SearchDirection?>> marks) {
    PainterPolygon cell(double x, double y, double w, double h, int color) =>
        PainterPolygon([
          (x, y),
          (x + w, y),
          (x + w, y + h),
          (x, y + h),
        ], color: color);
    final width = grid.width.toDouble(), height = grid.height.toDouble();
    return PainterScene(width, height, [
      cell(0, 0, width, height, _paper),
      for (final (y, row) in grid.rows.indexed)
        for (final (x, letter) in row.indexed) ...[
          if (marks[y][x] case final direction?)
            cell(x.toDouble(), y.toDouble(), 1, 1, _colors[direction]!),
          if (letter != gap)
            PainterText(
              x + 0.5,
              y + 0.5,
              letter,
              size: 0.75,
              color: marks[y][x] == null ? _ink : _paper,
            ),
        ],
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(WordSearchTool());
