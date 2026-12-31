/// Fläche eines Dreiecks aus Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const triangleAreaDefinition = ToolDefinition(
  id: 'triangle_area',
  aliases: [ToolAlias('EllipsoidTriangleArea_triangle_area')],
  titleKey: 'tool.triangle_area',
  descriptionKey: 'triangle_area.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  groups: ['group.triangles'],
  body: FormBody([
    FieldSpec('a', 'triangle.a', CoordinateFieldKind()),
    FieldSpec('b', 'triangle.b', CoordinateFieldKind()),
    FieldSpec('c', 'triangle.c', CoordinateFieldKind()),
    FieldSpec(
      'unit',
      'triangle_area.unit',
      UnitFieldKind(category: 'area'),
      defaultValue: 'square_meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['triangle_area.keywords'],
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
