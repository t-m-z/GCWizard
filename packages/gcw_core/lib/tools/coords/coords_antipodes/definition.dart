/// Punkt auf der anderen Seite der Erde: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsAntipodesDefinition = ToolDefinition(
  id: 'coords_antipodes',
  aliases: [ToolAlias('Antipodes_coords_antipodes')],
  titleKey: 'tool.coords_antipodes',
  descriptionKey: 'coords_antipodes.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'coordinate',
      'coords_antipodes.coordinate',
      CoordinateFieldKind(),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_antipodes.keywords'],
);
