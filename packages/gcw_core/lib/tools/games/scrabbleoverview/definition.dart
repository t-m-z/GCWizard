/// Alle Steine einer Scrabble-Ausgabe: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const scrabbleoverviewDefinition = ToolDefinition(
  id: 'scrabbleoverview',
  aliases: [ToolAlias('ScrabbleOverview_scrabbleoverview')],
  titleKey: 'tool.scrabbleoverview',
  descriptionKey: 'scrabbleoverview.description',
  category: 'games',
  body: FormBody([scrabbleVersionField]),
  keywords: ['scrabbleoverview.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Scrabble letter distributions',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://en.wikipedia.org/w/index.php?title=Wikipedia:Text_of_the_Creative_Commons_Attribution-ShareAlike_4.0_International_License&oldid=1162946924',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Scrabble_letter_distributions&oldid=1231431837',
    ),
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Scrabble',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://web.archive.org/web/20240718115628/https://creativecommons.org/licenses/by-sa/4.0/deed.de',
      sourceUrl:
          'https://de.wikipedia.org/w/index.php?title=Scrabble&oldid=245686434',
    ),
  ],
);
