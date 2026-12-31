/// Netze sechsseitiger Würfel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const dicenetsDefinition = ToolDefinition(
  id: 'dicenets',
  aliases: [ToolAlias('DiceNets_dicenets')],
  titleKey: 'tool.dicenets',
  descriptionKey: 'dicenets.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'die',
      'dicenets.die',
      ChoiceFieldKind([
        Choice('right', 'dicenets.die_right'),
        Choice('left', 'dicenets.die_left'),
      ]),
      defaultValue: 'right',
    ),
  ]),
  keywords: ['dicenets.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Dice: Arrangement',
      sourceUrl: 'https://web.archive.org/web/20261112170109/https://en.wikipedia.org/wiki/Dice#Arrangement#Arrangement',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://en.wikipedia.org/w/index.php?title=Wikipedia:Text_of_the_Creative_Commons_Attribution-ShareAlike_4.0_International_License&oldid=1162946924',
    ),
  ],
);
