/// Wegpunktprojektion: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const waypointProjectionDefinition = ToolDefinition(
  id: 'waypoint_projection',
  aliases: [
    ToolAlias('coords_waypointprojection', {'member': 'geodetic'}),
    ToolAlias('WaypointProjectionGeodetic_coords_waypointprojection', {
      'member': 'geodetic',
    }),
    ToolAlias('coords_rhumbline_projection', {'member': 'rhumbline'}),
    ToolAlias('WaypointProjectionRhumbline_coords_rhumbline_projection', {
      'member': 'rhumbline',
    }),
  ],
  titleKey: 'tool.waypoint_projection',
  descriptionKey: 'waypoint_projection.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FamilyBody(
    [
      Choice(
        'geodetic',
        'member.waypoint_projection_geodetic',
        descriptionKey: 'member.waypoint_projection_geodetic.description',
        keywords: ['waypoint_projection.geodetic.keywords'],
      ),
      Choice(
        'rhumbline',
        'member.waypoint_projection_rhumbline',
        descriptionKey: 'member.waypoint_projection_rhumbline.description',
        keywords: ['waypoint_projection.rhumbline.keywords'],
      ),
    ],
    [
      FieldSpec(
        'start',
        'waypoint_projection.coordinate',
        CoordinateFieldKind(),
      ),
      FieldSpec('distance', 'waypoint_projection.distance', DecimalFieldKind()),
      FieldSpec(
        'unit',
        'waypoint_projection.unit',
        UnitFieldKind(category: 'length'),
        defaultValue: 'meter',
      ),
      FieldSpec(
        'bearing',
        'waypoint_projection.bearing',
        DecimalFieldKind(compass: true),
      ),
      FieldSpec(
        'reverse',
        'waypoint_projection.reverse',
        FlagFieldKind(),
        defaultValue: false,
      ),
      ellipsoidField,
    ],
  ),
  keywords: ['waypoint_projection.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
    // Intervallsuche für „Rückwärts“; die alte App nannte die Quelle nur an
    // anderen Tools.
    ToolLicensePortedCode(
      author: 'Paul Kohut',
      title: 'GeoFormula and TerpsTest',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20250630134556/https://github.com/pkohut/GeoFormulas?tab=readme-ov-file#legal-stuff',
      sourceUrl: 'http://web.archive.org/web/20240812021538/https://github.com/pkohut/GeoFormulas',
    ),
  ],
);
