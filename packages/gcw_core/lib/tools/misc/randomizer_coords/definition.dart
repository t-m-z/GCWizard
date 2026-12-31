/// Zufällige Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerCoordsDefinition = ToolDefinition(
  id: 'randomizer_coords',
  aliases: [ToolAlias('RandomizerCoordinates_randomizer_coords')],
  titleKey: 'tool.randomizer_coords',
  descriptionKey: 'randomizer_coords.description',
  category: 'misc',
  opensTools: ['coords_openmap'],
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    FieldSpec(
      'area',
      'randomizer_coords.area',
      ChoiceFieldKind([
        Choice('bounds', 'randomizer_coords.bounds'),
        Choice('circle', 'randomizer_coords.circle'),
      ]),
      defaultValue: 'bounds',
    ),
    FieldSpec('first', 'randomizer_coords.first', CoordinateFieldKind()),
    FieldSpec(
      'second',
      'randomizer_coords.second',
      CoordinateFieldKind(),
      defaultValue: '',
      when: ShowWhen('area', {'bounds'}),
    ),
    FieldSpec(
      'distance',
      'randomizer_coords.distance',
      DecimalFieldKind(),
      defaultValue: 1000.0,
      when: ShowWhen('area', {'circle'}),
    ),
    FieldSpec(
      'unit',
      'randomizer_coords.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
      when: ShowWhen('area', {'circle'}),
    ),
    seedField,
    ellipsoidField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_coords.keywords'],
);
