/// Geohashing nach xkcd: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const geohashingDefinition = ToolDefinition(
  id: 'geohashing',
  aliases: [ToolAlias('Geohashing_geohashing')],
  titleKey: 'tool.geohashing',
  descriptionKey: 'geohashing.description',
  exampleKey: 'geohashing.example',
  category: 'crypto',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('field', 'geohashing.field', CoordinateFieldKind()),
    FieldSpec(
      'date',
      'geohashing.date',
      DateTimeFieldKind(time: false),
      defaultValue: '2005-05-26',
    ),
    FieldSpec(
      'dow_jones',
      'geohashing.dow_jones',
      DecimalFieldKind(),
      defaultValue: 0.0,
    ),
    ellipsoidField,
  ]),
  keywords: ['geohashing.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Randall Munroe',
      title: 'xkcd 426: Geohashing',
      sourceUrl: 'https://xkcd.com/426/',
      licenseType: ToolLicenseType.ccNc25,
    ),
  ],
);
