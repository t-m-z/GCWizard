/// Mittelpunkt zwischen zwei Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsCentertwopointsDefinition = ToolDefinition(
  id: 'coords_centertwopoints',
  aliases: [ToolAlias('CenterTwoPoints_coords_centertwopoints')],
  titleKey: 'tool.coords_centertwopoints',
  descriptionKey: 'coords_centertwopoints.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_centertwopoints.a', CoordinateFieldKind()),
    FieldSpec('b', 'coords_centertwopoints.b', CoordinateFieldKind()),
    FieldSpec(
      'unit',
      'coords_centertwopoints.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_centertwopoints.keywords'],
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
