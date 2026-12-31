/// Zahlen auf die Minuten einer Koordinate addieren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsDmmoffsetDefinition = ToolDefinition(
  id: 'coords_dmmoffset',
  aliases: [ToolAlias('DMMOffset_coords_dmmoffset')],
  titleKey: 'tool.coords_dmmoffset',
  descriptionKey: 'coords_dmmoffset.description',
  exampleKey: 'coords_dmmoffset.example',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('start', 'coords_dmmoffset.start', CoordinateFieldKind()),
    FieldSpec(
      'latitude',
      'coords_dmmoffset.latitude',
      IntegerFieldKind(min: -9999999, max: 9999999),
      defaultValue: 0,
    ),
    FieldSpec(
      'longitude',
      'coords_dmmoffset.longitude',
      IntegerFieldKind(min: -9999999, max: 9999999),
      defaultValue: 0,
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_dmmoffset.keywords'],
);
