/// Tierkreiszeichen und ihre Eigenschaften: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import 'signs.dart';

const _attributes = [
  'date',
  'astronomical',
  'house',
  'element',
  'quality',
  'polarity',
  'planet',
];

const _ophiuchus = ['ophiuchus', 'ophiuchus_astronomical'];

final class ZodiacTool extends CalcTool<ZodiacModel> {
  const ZodiacTool();

  @override
  ToolDefinition get definition => zodiacDefinition;

  @override
  ZodiacModel create(FieldValues values) => (view: values.choice('view'));

  @override
  Result<ToolOutput> run(ZodiacModel model, RunContext ctx) {
    for (final sign in zodiacSigns) {
      if (sign.id == model.view) return Ok(_sign(sign));
    }
    return Ok(_all(model.view.substring('all_'.length)));
  }

  static ToolOutput _sign(ZodiacSign sign) => SectionsOutput([
    (
      labelKey: 'zodiac.${sign.id}',
      output: _table('attribute', [
        for (final attribute in _attributes)
          [attribute, _value(sign, attribute)],
        if (sign.otherPlanet.isNotEmpty) ['other_planet', sign.otherPlanet],
      ]),
    ),
    // Astronomisch folgt auf den Skorpion der Schlangenträger.
    if (sign.id == 'scorpio')
      (labelKey: 'zodiac.additional', output: _table('sign', [_ophiuchus])),
    (
      labelKey: 'zodiac.note',
      output: _notes(const ['note_date', 'note_astronomical']),
    ),
  ]);

  static ToolOutput _all(String attribute) {
    final table = _table('sign', [
      for (final sign in zodiacSigns) ...[
        [sign.id, _value(sign, attribute)],
        if (attribute == 'astronomical' && sign.id == 'scorpio') _ophiuchus,
        if (attribute == 'planet' && sign.otherPlanet.isNotEmpty)
          [sign.id, sign.otherPlanet],
      ],
    ]);
    return attribute == 'date' || attribute == 'astronomical'
        ? SectionsOutput([
            (labelKey: 'zodiac.$attribute', output: table),
            (labelKey: 'zodiac.note', output: _notes(['note_$attribute'])),
          ])
        : table;
  }

  static String _value(ZodiacSign sign, String attribute) =>
      switch (attribute) {
        'house' => '${sign.house}',
        'element' => sign.element,
        'quality' => sign.quality,
        'polarity' => sign.polarity,
        'planet' => sign.planet,
        _ => '${sign.id}_$attribute',
      };

  static TableOutput _table(String first, List<List<String>> rows) =>
      TableOutput(
        ['zodiac.$first', 'zodiac.value'],
        [
          for (final [name, value] in rows)
            [
              'zodiac.$name',
              int.tryParse(value) == null ? 'zodiac.$value' : value,
            ],
        ],
        translatedColumns: const {0, 1},
        sortTranslated: false,
      );

  static TableOutput _notes(List<String> notes) => TableOutput(
    const ['zodiac.note'],
    [
      for (final note in notes) ['zodiac.$note'],
    ],
    translatedColumns: const {0},
    sortTranslated: false,
  );
}

ToolEntry createEntry() => const ToolEntry(ZodiacTool());
