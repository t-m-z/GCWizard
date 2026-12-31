/// Schnittpunkte dreier Kreise: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersectthreecirclesDefinition = ToolDefinition(
  id: 'coords_intersectthreecircles',
  aliases: [ToolAlias('IntersectThreeCircles_coords_intersectthreecircles')],
  titleKey: 'tool.coords_intersectthreecircles',
  descriptionKey: 'coords_intersectthreecircles.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_intersectthreecircles.a', CoordinateFieldKind()),
    FieldSpec(
      'radius_a',
      'coords_intersectthreecircles.radius_a',
      DecimalFieldKind(),
    ),
    FieldSpec('b', 'coords_intersectthreecircles.b', CoordinateFieldKind()),
    FieldSpec(
      'radius_b',
      'coords_intersectthreecircles.radius_b',
      DecimalFieldKind(),
    ),
    FieldSpec('c', 'coords_intersectthreecircles.c', CoordinateFieldKind()),
    FieldSpec(
      'radius_c',
      'coords_intersectthreecircles.radius_c',
      DecimalFieldKind(),
    ),
    FieldSpec(
      'unit',
      'coords_intersectthreecircles.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_intersectthreecircles.keywords'],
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
