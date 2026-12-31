/// Rückwärtseinschnitt: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsResectionDefinition = ToolDefinition(
  id: 'coords_resection',
  aliases: [ToolAlias('Resection_coords_resection')],
  titleKey: 'tool.coords_resection',
  descriptionKey: 'coords_resection.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_resection.a', CoordinateFieldKind()),
    FieldSpec('angle_ab', 'coords_resection.angle_ab', DecimalFieldKind()),
    FieldSpec('b', 'coords_resection.b', CoordinateFieldKind()),
    FieldSpec('angle_bc', 'coords_resection.angle_bc', DecimalFieldKind()),
    FieldSpec('c', 'coords_resection.c', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['coords_resection.keywords'],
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
