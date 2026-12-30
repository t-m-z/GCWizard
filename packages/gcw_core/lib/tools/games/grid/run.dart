/// Gitter und kariertes Papier: das Tool.
library;

import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/grid_layout.dart';
import 'logic/grid_marks.dart';
import 'logic/grid_scene.dart';
import 'model.dart';

final class GridTool extends CalcTool<GridModel> implements HasBoardInput {
  const GridTool();

  @override
  ToolDefinition get definition => gridDefinition;

  @override
  GridModel create(FieldValues values) => (
    layout: _layout(values.toMap()),
    lines: values.choice('draw') == 'lines',
    marks: values.text('marks'),
  );

  /// Auch für die Rohwerte des Formulars, solange eine Zahl noch nicht passt.
  static GridLayout _layout(Map<String, Object?> values) {
    int size(String id) => switch (values[id]) {
      final int size => size.clamp(1, maxGridSize),
      _ => 10,
    };
    String text(String id) => '${values[id] ?? ''}';
    return GridLayout.preset(text('preset')) ??
        GridLayout(
          boxes: values['type'] != 'intersections',
          columns: size('columns'),
          rows: size('rows'),
          boxLabels: text('box_labels'),
          columnLabels: text('column_labels'),
          rowLabels: text('row_labels'),
          corner: text('corner'),
          vertical: values['direction'] == 'vertical',
          path: text('path'),
        );
  }

  @override
  BoardInput boardInput(Map<String, Object?> values) => gridInput(
    _layout(values),
    '${values['marks'] ?? ''}',
    lines: values['draw'] == 'lines',
    color: markLetters[values['color']],
  );

  @override
  Result<ToolOutput> run(GridModel model, RunContext ctx) {
    final (:marks, :unknown) = readMarks(model.marks);
    if (unknown.isNotEmpty) {
      return Err(
        AppException(
          'error_grid_mark',
          fields: {'field': 'marks', 'mark': unknown.first},
        ),
      );
    }
    return Ok(
      SceneOutput(
        [gridScene(model.layout, marks, lines: model.lines)],
        name: definition.id,
        display: writeMarks(marks),
        large: true,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(GridTool());
