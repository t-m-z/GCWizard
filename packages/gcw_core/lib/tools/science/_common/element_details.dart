/// Daten eines Elements als Ausgabe, für die Liste und für die Tafel.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/periodic_table/elements_of_geocaching.dart';
import '../../../domain/periodic_table/periodic_table.dart';
import '../../../src/output.dart';

/// Alle Daten zu [element], ein Abschnitt je Tabelle.
ToolOutput elementDetails(PeriodicElement element) => SectionsOutput([
  (
    labelKey: element.nameKey,
    output: TableOutput(
      const ['periodictable_dataview.property', 'periodictable_dataview.value'],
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
              final days => durationText(days),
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

String _key(String name) => 'periodictable_dataview.$name';

String _temperature(double? celsius) => celsius == null
    ? _key('unknown')
    : [
        '${celsius.toStringAsFixed(1)} °C',
        '${(celsius + 273.15).toStringAsFixed(1)} K',
        '${(celsius * 1.8 + 32).toStringAsFixed(1)} °F',
      ].join(' · ');

/// [days] in der größten passenden Einheit; ein Jahr hat 365 Tage.
String durationText(double days) {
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

/// Dasselbe für die „Elements of Geocaching“.
ToolOutput geocachingDetails(GeocachingElement element) => SectionsOutput([
  (
    labelKey: element.nameKey,
    output: TableOutput(
      const [
        'elementsofgeocaching_dataview.property',
        'elementsofgeocaching_dataview.value',
      ],
      [
        ['elementsofgeocaching_dataview.group', '${element.group}'],
        ['elementsofgeocaching_dataview.period', '${element.period}'],
        [
          'elementsofgeocaching_dataview.type',
          'elementsofgeocaching_dataview.filter_${element.type}',
        ],
        [
          'elementsofgeocaching_dataview.color',
          'periodic_table.color_${geocachingTypeColors[element.type]}',
        ],
      ],
      translatedColumns: const {0, 1},
      sortTranslated: false,
    ),
  ),
]);
