/// Rektaszension und Grad: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rightAscensionToDegreeDefinition = ToolDefinition(
  id: 'right_ascension_to_degree',
  aliases: [ToolAlias('RightAscensionToDegree_right_ascension_to_degree')],
  titleKey: 'tool.right_ascension_to_degree',
  descriptionKey: 'right_ascension_to_degree.description',
  exampleKey: 'right_ascension_to_degree.example',
  category: 'science',
  groups: ['group.astronomy'],
  body: FormBody([
    FieldSpec(
      'direction',
      'right_ascension_to_degree.direction',
      ChoiceFieldKind([
        Choice('degrees', 'right_ascension_to_degree.direction_degrees'),
        Choice(
          'right_ascension',
          'right_ascension_to_degree.direction_right_ascension',
        ),
      ]),
      defaultValue: 'degrees',
    ),
    FieldSpec(
      'value',
      'right_ascension_to_degree.value',
      TextFieldKind(),
      defaultValue: '4:27:40.386',
    ),
  ]),
  keywords: ['right_ascension_to_degree.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Equatorial coordinate system',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Equatorial_coordinate_system&oldid=1228085432',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicensePortedCode(
      author: '@max-mapper (Github)',
      title: 'equatorial',
      sourceUrl: 'https://web.archive.org/web/20240819162607/https://github.com/max-mapper/equatorial',
      licenseType: ToolLicenseType.githubDefault,
    ),
  ],
);
