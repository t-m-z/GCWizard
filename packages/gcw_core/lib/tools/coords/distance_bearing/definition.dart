/// Distanz und Peilung zwischen zwei Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const distanceBearingDefinition = ToolDefinition(
  id: 'distance_bearing',
  aliases: [
    ToolAlias('coords_distancebearing', {'member': 'geodetic'}),
    ToolAlias('DistanceBearingGeodetic_coords_distancebearing', {
      'member': 'geodetic',
    }),
    ToolAlias('coords_rhumbline_distancebearing', {'member': 'rhumbline'}),
    ToolAlias('DistanceBearingRhumbline_coords_rhumbline_distancebearing', {
      'member': 'rhumbline',
    }),
  ],
  titleKey: 'tool.distance_bearing',
  descriptionKey: 'distance_bearing.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FamilyBody(
    [
      Choice(
        'geodetic',
        'member.distance_bearing_geodetic',
        descriptionKey: 'member.distance_bearing_geodetic.description',
        keywords: ['distance_bearing.geodetic.keywords'],
      ),
      Choice(
        'rhumbline',
        'member.distance_bearing_rhumbline',
        descriptionKey: 'member.distance_bearing_rhumbline.description',
        keywords: ['distance_bearing.rhumbline.keywords'],
      ),
    ],
    [
      FieldSpec('a', 'distance_bearing.a', CoordinateFieldKind()),
      FieldSpec('b', 'distance_bearing.b', CoordinateFieldKind()),
      FieldSpec(
        'unit',
        'distance_bearing.unit',
        UnitFieldKind(category: 'length'),
        defaultValue: 'meter',
      ),
      ellipsoidField,
    ],
  ),
  keywords: ['distance_bearing.keywords'],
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
