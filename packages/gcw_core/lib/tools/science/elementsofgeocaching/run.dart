/// Tafel der „Elements of Geocaching“: das Tool.
library;

import '../../../domain/periodic_table/elements_of_geocaching.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/element_board.dart';
import '../_common/element_details.dart';
import 'definition.dart';
import 'model.dart';

/// Farben der alten App.
const _colors = {
  'geomag': 0xFF72B391,
  'containers': 0xFFFCF96A,
  'gps': 0xFFB493C2,
  'types': 0xFF9AD4E2,
  'inert': 0xFF46AFCF,
  'groundspeak': 0xFFE23A91,
  'variations': 0xFFEC9EC5,
};

final List<ElementCell> _cells = [
  for (final (i, element) in geocachingElements.indexed)
    (
      symbol: element.symbol,
      number: i + 1,
      column: element.group,
      row: element.period.toDouble(),
      color: _colors[element.type]!,
      secondColor: null,
      textColor: elementText,
    ),
];

final List<ElementLabel> _labels = [
  for (var period = 1; period <= 5; period++)
    (text: '$period', x: 0.5, y: (period + 0.5) * elementHeight),
  for (var group = 1; group <= 9; group++)
    (
      text: '$group',
      x: group + 0.5,
      y:
          (switch (group) {
                1 || 9 => 0,
                2 || 8 => 1,
                _ => 2,
              } +
              0.7) *
          elementHeight,
    ),
];

final class ElementsofgeocachingTool extends CalcTool<ElementsofgeocachingModel>
    implements HasBoardInput {
  const ElementsofgeocachingTool();

  @override
  ToolDefinition get definition => elementsofgeocachingDefinition;

  @override
  ElementsofgeocachingModel create(FieldValues values) =>
      values.text('element');

  @override
  BoardInput boardInput(Map<String, Object?> values) => elementBoard(
    _cells,
    _labels,
    width: 10,
    rows: 6,
    current: '${values['element'] ?? ''}',
    helperKey: 'elementsofgeocaching.helper',
  );

  @override
  Result<ToolOutput> run(ElementsofgeocachingModel model, RunContext ctx) {
    final cell = elementNamed(_cells, model);
    return cell == null
        ? const Err(
            AppException('error_element_unknown', fields: {'field': 'element'}),
          )
        : Ok(geocachingDetails(geocachingElements[_cells.indexOf(cell)]));
  }
}

ToolEntry createEntry() => const ToolEntry(ElementsofgeocachingTool());
