/// Daten der chemischen Elemente: das Tool.
library;

import '../../../domain/periodic_table/periodic_table.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/element_details.dart';
import 'definition.dart';
import 'model.dart';

final class PeriodictableDataviewTool
    extends CalcTool<PeriodictableDataviewModel> {
  const PeriodictableDataviewTool();

  @override
  ToolDefinition get definition => periodictableDataviewDefinition;

  @override
  PeriodictableDataviewModel create(FieldValues values) => (
    element: values.choice('element'),
    filter: values.choice('filter'),
    attribute: values.choice('attribute'),
    descending: values.flag('descending'),
  );

  @override
  Result<ToolOutput> run(PeriodictableDataviewModel model, RunContext ctx) {
    final element = periodicElements
        .where((element) => element.symbol.toLowerCase() == model.element)
        .firstOrNull;
    return Ok(element == null ? _list(model) : elementDetails(element));
  }

  /// Elemente ohne den gesuchten Wert fehlen in der Liste.
  static ToolOutput _list(PeriodictableDataviewModel model) {
    final found = [
      for (final element in periodicElements)
        if (_matches(element, model.filter))
          if (_value(element, model.attribute) case final value?)
            (element, value),
    ];
    if (found.isEmpty) return const TextOutput('');
    final direction = model.descending ? -1 : 1;
    found.sort((a, b) {
      final order = a.$2.compareTo(b.$2);
      return direction * (order == 0 ? a.$1.number - b.$1.number : order);
    });
    return TableOutput(
      [
        'periodictable_dataview.rank',
        'periodictable_dataview.element',
        'periodictable_dataview.attribute_${model.attribute}',
      ],
      [
        for (final (i, (element, value)) in found.indexed)
          [
            '${i + 1}',
            element.nameKey,
            model.attribute == 'half_life'
                ? durationText(value.toDouble())
                : displayNumber(value),
          ],
      ],
      links: TableLinks('periodictable', 'element', {
        for (final (element, _) in found) element.nameKey: element.symbol,
      }, column: 1),
      translatedColumns: const {1},
      sortTranslated: false,
    );
  }

  static bool _matches(PeriodicElement element, String filter) =>
      switch (filter) {
        'all' => true,
        'subgroup_8' => element.group >= 8 && element.group <= 10,
        'natural' => !element.synthetic,
        'synthetic' => element.synthetic,
        'radioactive' => element.radioactive,
        'not_radioactive' => !element.radioactive,
        _ =>
          filter == 'group_${element.group}' ||
              filter == 'period_${element.period}' ||
              filter == element.series ||
              filter == element.state.name,
      };

  static num? _value(PeriodicElement element, String attribute) =>
      switch (attribute) {
        'mass' => element.mass,
        'melting_point' => element.meltingPoint,
        'boiling_point' => element.boilingPoint,
        'electronegativity' =>
          element.electronegativity == noElectronegativity
              ? null
              : element.electronegativity,
        'density' => element.density,
        'half_life' => element.halfLife,
        'isotope' => element.isotope,
        _ => element.number,
      };
}

ToolEntry createEntry() => const ToolEntry(PeriodictableDataviewTool());
