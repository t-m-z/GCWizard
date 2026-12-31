/// Winkel zwischen zwei Peilungen in gleiche Teile teilen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsSegmentbearingsDefinition = ToolDefinition(
  id: 'coords_segmentbearings',
  aliases: [ToolAlias('SegmentBearings_coords_segmentbearings')],
  titleKey: 'tool.coords_segmentbearings',
  descriptionKey: 'coords_segmentbearings.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('start', 'coords_segmentbearings.start', CoordinateFieldKind()),
    FieldSpec('bearing_1', 'coords_segmentbearings.bearing_1', TextFieldKind()),
    FieldSpec('bearing_2', 'coords_segmentbearings.bearing_2', TextFieldKind()),
    FieldSpec(
      'segments',
      'coords_segmentbearings.segments',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 2,
    ),
    FieldSpec(
      'distance',
      'coords_segmentbearings.distance',
      DecimalFieldKind(),
    ),
    FieldSpec(
      'unit',
      'coords_segmentbearings.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_segmentbearings.keywords'],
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
