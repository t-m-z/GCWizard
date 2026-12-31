/// Schnittpunkte zweier Kreise: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersecttwocirclesDefinition = ToolDefinition(
  id: 'coords_intersecttwocircles',
  aliases: [ToolAlias('IntersectTwoCircles_coords_intersecttwocircles')],
  titleKey: 'tool.coords_intersecttwocircles',
  descriptionKey: 'coords_intersecttwocircles.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_intersecttwocircles.a', CoordinateFieldKind()),
    FieldSpec(
      'radius_a',
      'coords_intersecttwocircles.radius_a',
      DecimalFieldKind(),
    ),
    FieldSpec('b', 'coords_intersecttwocircles.b', CoordinateFieldKind()),
    FieldSpec(
      'radius_b',
      'coords_intersecttwocircles.radius_b',
      DecimalFieldKind(),
    ),
    FieldSpec(
      'unit',
      'coords_intersecttwocircles.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_intersecttwocircles.keywords'],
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
