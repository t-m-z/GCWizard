/// Periodensystem der Elemente: das Tool.
library;

import '../../../domain/periodic_table/periodic_table.dart';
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

// Farben der alten App nach dem Zustand bei 20 °C, daneben die hellere für
// radioaktive Elemente.
const _colors = {
  ElementState.solid: (0xFF7DB9FF, 0xFFCAE3FF),
  ElementState.liquid: (0xFFA6FC82, 0xFFDDFECF),
  ElementState.gas: (0xFFFFA4A4, 0xFFFFDBDB),
  ElementState.unknown: (0xFFC4C4C4, 0xFFEBEBEB),
};

/// Symbole künstlicher Elemente.
const _synthetic = 0xFFB71C1C;

/// Lanthanoide und Actinoide stehen in zwei Zeilen unter der Tafel.
final List<ElementCell> _cells = [
  for (final element in periodicElements)
    (
      symbol: element.symbol,
      number: element.number,
      column: switch (element.series) {
        'lanthanides' => element.number - 57 + 4,
        'actinides' => element.number - 89 + 4,
        _ => element.group,
      },
      row: switch (element.series) {
        'lanthanides' => 8.5,
        'actinides' => 9.5,
        _ => element.period.toDouble(),
      },
      color: _colors[element.state]!.$1,
      secondColor: element.radioactive ? _colors[element.state]!.$2 : null,
      textColor: element.synthetic ? _synthetic : elementText,
    ),
];

/// Haupt- und Nebengruppen. VIII steht einmal für die Gruppen 8 bis 10.
String _romanOf(int group) => group == 8 || group == 10
    ? ''
    : const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'][group == 9
          ? 7
          : (group - 1) % 10];

/// Zeile über dem obersten Element jeder Gruppe.
int _top(int group) => switch (group) {
  1 || 18 => 0,
  2 || >= 13 => 1,
  _ => 3,
};

final List<ElementLabel> _labels = [
  for (var period = 1; period <= 7; period++)
    (text: '$period', x: 0.5, y: (period + 0.5) * elementHeight),
  for (var group = 1; group <= 18; group++) ...[
    (text: '$group', x: group + 0.5, y: (_top(group) + 0.45) * elementHeight),
    (
      text: _romanOf(group),
      x: group + 0.5,
      y: (_top(group) + 0.8) * elementHeight,
    ),
  ],
  (text: '*', x: 3.5, y: 6.5 * elementHeight),
  (text: '**', x: 3.5, y: 7.5 * elementHeight),
  (text: '* 57-71', x: 3, y: 9 * elementHeight),
  (text: '** 89-103', x: 2.75, y: 10 * elementHeight),
];

final class PeriodictableTool extends CalcTool<PeriodictableModel>
    implements HasBoardInput {
  const PeriodictableTool();

  @override
  ToolDefinition get definition => periodictableDefinition;

  @override
  PeriodictableModel create(FieldValues values) => values.text('element');

  @override
  BoardInput boardInput(Map<String, Object?> values) => elementBoard(
    _cells,
    _labels,
    width: 19,
    rows: 10.5,
    current: '${values['element'] ?? ''}',
    helperKey: 'periodictable.helper',
  );

  @override
  Result<ToolOutput> run(PeriodictableModel model, RunContext ctx) {
    final cell = elementNamed(_cells, model);
    return cell == null
        ? const Err(
            AppException('error_element_unknown', fields: {'field': 'element'}),
          )
        : Ok(elementDetails(periodicElements[_cells.indexOf(cell)]));
  }
}

ToolEntry createEntry() => const ToolEntry(PeriodictableTool());
