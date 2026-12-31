/// Navajo-Liste: Wörterbuch der Codesprecher: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const navajolistDefinition = ToolDefinition(
  id: 'navajolist',
  aliases: [ToolAlias('NavajoList_navajolist')],
  titleKey: 'tool.navajolist',
  descriptionKey: 'navajolist.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec(
      'source',
      'navajolist.source',
      ChoiceFieldKind([
        Choice('alphabet', 'navajolist.source_alphabet'),
        Choice('dictionary', 'navajolist.source_dictionary'),
      ]),
      defaultValue: 'alphabet',
    ),
  ]),
  keywords: ['navajolist.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Naval History and Heritage Command',
      title: "Navajo Code Talkers' Dictionary",
      sourceUrl: 'https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/n/navajo-code-talker-dictionary.html',
    ),
  ],
);
