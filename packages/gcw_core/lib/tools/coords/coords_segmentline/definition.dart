/// Strecke in gleich lange Abschnitte teilen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsSegmentlineDefinition = ToolDefinition(
  id: 'coords_segmentline',
  aliases: [ToolAlias('SegmentLine_coords_segmentline')],
  titleKey: 'tool.coords_segmentline',
  descriptionKey: 'coords_segmentline.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('start', 'coords_segmentline.start', CoordinateFieldKind()),
    FieldSpec('end', 'coords_segmentline.end', CoordinateFieldKind()),
    FieldSpec(
      'segments',
      'coords_segmentline.segments',
      IntegerFieldKind(min: 2, max: 1000),
      defaultValue: 2,
    ),
    FieldSpec(
      'unit',
      'coords_segmentline.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_segmentline.keywords'],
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
