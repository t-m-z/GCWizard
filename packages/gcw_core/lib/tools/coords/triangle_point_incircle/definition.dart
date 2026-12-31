/// Inkreis eines Dreiecks aus Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const trianglePointIncircleDefinition = ToolDefinition(
  id: 'triangle_point_incircle',
  aliases: [ToolAlias('EllipsoidTriangleIncircle_triangle_point_incircle')],
  titleKey: 'tool.triangle_point_incircle',
  descriptionKey: 'triangle_point_incircle.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  groups: ['group.triangles'],
  body: FormBody([
    FieldSpec('a', 'triangle.a', CoordinateFieldKind()),
    FieldSpec('b', 'triangle.b', CoordinateFieldKind()),
    FieldSpec('c', 'triangle.c', CoordinateFieldKind()),
    FieldSpec(
      'unit',
      'triangle.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['triangle_point_incircle.keywords'],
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
