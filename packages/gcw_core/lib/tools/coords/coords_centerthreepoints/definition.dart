/// Punkt mit gleichem Abstand zu drei Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsCenterthreepointsDefinition = ToolDefinition(
  id: 'coords_centerthreepoints',
  aliases: [ToolAlias('CenterThreePoints_coords_centerthreepoints')],
  titleKey: 'tool.coords_centerthreepoints',
  descriptionKey: 'coords_centerthreepoints.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_centerthreepoints.a', CoordinateFieldKind()),
    FieldSpec('b', 'coords_centerthreepoints.b', CoordinateFieldKind()),
    FieldSpec('c', 'coords_centerthreepoints.c', CoordinateFieldKind()),
    FieldSpec(
      'unit',
      'coords_centerthreepoints.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_centerthreepoints.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
    ToolLicensePortedCode(
      author:
          'Kirk Kuykendall, Charles \'@cffk\' Karney (gis.stackexchange.com)',
      title: 'Answer: How can I use ArcGIS 10.1 to find a geodesic equidistant point defined by three points?',
      sourceUrl: 'http://web.archive.org/web/20240909104633/https://gis.stackexchange.com/revisions/63083/4',
      licenseType: ToolLicenseType.ccBySa3,
      licenseUrl: 'http://web.archive.org/web/20240909124039/https://gis.stackexchange.com/posts/63083/timeline',
    ),
    ToolLicenseOnlineArticle(
      author: 'Rod Stephens',
      year: 2001,
      month: 11,
      day: 8,
      title: 'Draw a circle through three points in C#',
      sourceUrl: 'http://web.archive.org/web/20140428104056/http://blog.csharphelper.com/2011/11/08/draw-a-circle-through-three-points-in-c.aspx',
    ),
  ],
);
