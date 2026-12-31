/// Mittelwert mehrerer Standortmessungen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsAveragingDefinition = ToolDefinition(
  id: 'coords_averaging',
  aliases: [ToolAlias('CoordinateAveraging_coords_averaging')],
  titleKey: 'tool.coords_averaging',
  descriptionKey: 'coords_averaging.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: CustomBody(CustomKind.input, [
    FieldSpec(
      'measurements',
      'coords_averaging.measurements',
      TextFieldKind(multiline: true),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_averaging.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
  ],
);
