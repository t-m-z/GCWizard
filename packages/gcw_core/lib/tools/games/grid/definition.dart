/// Gitter und kariertes Papier: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gridDefinition = ToolDefinition(
  id: 'grid',
  aliases: [ToolAlias('Grid_grid')],
  titleKey: 'tool.grid',
  descriptionKey: 'grid.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'preset',
      'grid.preset',
      ChoiceFieldKind([
        Choice('custom', 'grid.preset_custom'),
        Choice('intersections_5x5', 'grid.preset_intersections_5x5'),
        Choice('intersections_6x6', 'grid.preset_intersections_6x6'),
        Choice('intersections_7x7', 'grid.preset_intersections_7x7'),
        Choice('intersections_8x8', 'grid.preset_intersections_8x8'),
        Choice('intersections_9x9', 'grid.preset_intersections_9x9'),
        Choice('intersections_10x10', 'grid.preset_intersections_10x10'),
        Choice('boxes_5x5', 'grid.preset_boxes_5x5'),
        Choice('boxes_6x6', 'grid.preset_boxes_6x6'),
        Choice('boxes_7x7', 'grid.preset_boxes_7x7'),
        Choice('boxes_8x8', 'grid.preset_boxes_8x8'),
        Choice('boxes_9x9', 'grid.preset_boxes_9x9'),
        Choice('boxes_10x10', 'grid.preset_boxes_10x10'),
        Choice('chessboard', 'grid.preset_chessboard'),
        Choice('germanlotto', 'grid.preset_germanlotto'),
        Choice('germantoto6from45', 'grid.preset_germantoto6from45'),
        Choice('eurojackpot5from50', 'grid.preset_eurojackpot5from50'),
      ]),
      defaultValue: 'boxes_10x10',
    ),
    FieldSpec(
      'draw',
      'grid.draw',
      ChoiceFieldKind([
        Choice('points', 'grid.draw_points'),
        Choice('lines', 'grid.draw_lines'),
      ]),
      defaultValue: 'points',
    ),
    FieldSpec(
      'color',
      'grid.color',
      ChoiceFieldKind([
        Choice('red', 'grid.color_red'),
        Choice('yellow', 'grid.color_yellow'),
        Choice('blue', 'grid.color_blue'),
        Choice('green', 'grid.color_green'),
        Choice('black', 'grid.color_black'),
        Choice('white', 'grid.color_white'),
        Choice('eraser', 'grid.color_eraser'),
      ]),
      defaultValue: 'red',
    ),
    FieldSpec('marks', 'grid.marks', BoardFieldKind(), defaultValue: ''),
    FieldSpec(
      'type',
      'grid.type',
      ChoiceFieldKind([
        Choice('boxes', 'grid.type_boxes'),
        Choice('intersections', 'grid.type_intersections'),
      ]),
      defaultValue: 'boxes',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'columns',
      'grid.columns',
      IntegerFieldKind(min: 1, max: 60),
      defaultValue: 10,
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'rows',
      'grid.rows',
      IntegerFieldKind(min: 1, max: 60),
      defaultValue: 10,
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'box_labels',
      'grid.box_labels',
      TextFieldKind(),
      defaultValue: '1-100',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'column_labels',
      'grid.column_labels',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'row_labels',
      'grid.row_labels',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'corner',
      'grid.corner',
      ChoiceFieldKind([
        Choice('top_left', 'grid.corner_top_left'),
        Choice('top_right', 'grid.corner_top_right'),
        Choice('bottom_left', 'grid.corner_bottom_left'),
        Choice('bottom_right', 'grid.corner_bottom_right'),
      ]),
      defaultValue: 'top_left',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'direction',
      'grid.direction',
      ChoiceFieldKind([
        Choice('horizontal', 'grid.direction_horizontal'),
        Choice('vertical', 'grid.direction_vertical'),
      ]),
      defaultValue: 'horizontal',
      when: ShowWhen('preset', {'custom'}),
    ),
    FieldSpec(
      'path',
      'grid.path',
      ChoiceFieldKind([
        Choice('aligned', 'grid.path_aligned'),
        Choice('alternated', 'grid.path_alternated'),
        Choice('spiral', 'grid.path_spiral'),
      ]),
      defaultValue: 'aligned',
      when: ShowWhen('preset', {'custom'}),
    ),
  ]),
  keywords: ['grid.keywords'],
);
