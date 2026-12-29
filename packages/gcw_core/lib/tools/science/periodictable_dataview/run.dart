/// Daten der chemischen Elemente: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/periodic_table/periodic_table.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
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
    return Ok(element == null ? _list(model) : _details(element));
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
                ? _duration(value.toDouble())
                : displayNumber(value),
          ],
      ],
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

  static ToolOutput _details(PeriodicElement element) => SectionsOutput([
    (
      labelKey: element.nameKey,
      output: TableOutput(
        const [
          'periodictable_dataview.property',
          'periodictable_dataview.value',
        ],
        [
          for (final (key, value) in [
            ('group', _key('filter_group_${element.group}')),
            if (element.series case final series?)
              ('series', _key('filter_$series')),
            ('period', '${element.period}'),
            ('state', _key('filter_${element.state.name}')),
            ('melting', _temperature(element.meltingPoint)),
            ('boiling', _temperature(element.boilingPoint)),
            ('attribute_density', displayNumber(element.density)),
            ('attribute_mass', displayNumber(element.mass)),
            (
              'attribute_electronegativity',
              switch (element.electronegativity) {
                null => _key('unknown'),
                noElectronegativity => _key('none'),
                final value => displayNumber(value),
              },
            ),
            (
              'occurrence',
              _key(element.synthetic ? 'filter_synthetic' : 'filter_natural'),
            ),
            (
              'radioactivity',
              _key(
                element.radioactive
                    ? 'filter_radioactive'
                    : 'filter_not_radioactive',
              ),
            ),
            (
              'attribute_half_life',
              switch (element.halfLife) {
                null => _key('stable'),
                final days => _duration(days),
              },
            ),
            ('attribute_isotope', '${element.isotope}'),
          ])
            [_key(key), value],
        ],
        translatedColumns: const {0, 1},
        sortTranslated: false,
      ),
    ),
    if (element.notes.isNotEmpty)
      (
        labelKey: 'periodictable_dataview.notes',
        output: TableOutput(
          const ['periodictable_dataview.note'],
          [
            for (final note in element.notes) [note],
          ],
          translatedColumns: const {0},
          sortTranslated: false,
        ),
      ),
  ]);

  static String _key(String name) => 'periodictable_dataview.$name';

  static String _temperature(double? celsius) => celsius == null
      ? _key('unknown')
      : [
          '${celsius.toStringAsFixed(1)} °C',
          '${(celsius + 273.15).toStringAsFixed(1)} K',
          '${(celsius * 1.8 + 32).toStringAsFixed(1)} °F',
        ].join(' · ');

  /// [days] in der größten passenden Einheit; ein Jahr hat 365 Tage.
  static String _duration(double days) {
    const units = [
      (365.0, 'a'),
      (1.0, 'd'),
      (1 / 24, 'h'),
      (1 / 1440, 'min'),
      (1 / 86400, 's'),
    ];
    final years = days / 365;
    if (years >= 1e6) {
      final [digits, exponent] = years.toStringAsExponential(3).split('e+');
      return '${decimalText(double.parse(digits), 3)} · 10^$exponent a';
    }
    for (final (size, unit) in units) {
      // Ohne Toleranz wäre eine Stunde manchmal 60 Minuten.
      if (days >= size * (1 - 1e-9)) {
        return '${decimalText(days / size, 2)} $unit';
      }
    }
    return '${decimalText(days * 86400000, 2)} ms';
  }
}

ToolEntry createEntry() => const ToolEntry(PeriodictableDataviewTool());
