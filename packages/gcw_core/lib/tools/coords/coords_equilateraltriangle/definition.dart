/// Dritte Ecke eines gleichseitigen Dreiecks: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsEquilateraltriangleDefinition = ToolDefinition(
  id: 'coords_equilateraltriangle',
  aliases: [ToolAlias('EquilateralTriangle_coords_equilateraltriangle')],
  titleKey: 'tool.coords_equilateraltriangle',
  descriptionKey: 'coords_equilateraltriangle.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_equilateraltriangle.a', CoordinateFieldKind()),
    FieldSpec('b', 'coords_equilateraltriangle.b', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['coords_equilateraltriangle.keywords'],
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
