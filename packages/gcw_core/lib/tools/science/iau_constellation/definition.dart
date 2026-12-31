/// Liste der Sternbilder: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const iauConstellationDefinition = ToolDefinition(
  id: 'iau_constellation',
  aliases: [ToolAlias('IAUAllConstellations_iau_constellation')],
  titleKey: 'tool.iau_constellation',
  descriptionKey: 'iau_constellation.description',
  category: 'science',
  opensTools: ['iau_single_constellation'],
  groups: ['group.astronomy'],
  body: FormBody([
    FieldSpec(
      'show',
      'iau_constellation.show',
      ChoiceFieldKind([
        Choice('iau_name', 'constellation.iau_name'),
        Choice('star', 'constellation.star'),
        Choice('magnitude', 'constellation.magnitude'),
        Choice('area', 'constellation.area'),
        Choice('visibility', 'constellation.visibility'),
        Choice('position', 'constellation.position'),
        Choice('iau', 'constellation.iau'),
        Choice('nasa', 'constellation.nasa'),
      ]),
      defaultValue: 'star',
    ),
  ]),
  keywords: ['iau_constellation.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Liste der Sternbilder',
      sourceUrl: 'https://de.wikipedia.org/wiki/Liste_der_Sternbilder',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
