/// Bingo-Rufe: Metadaten.
library;

import '../../../src/tool.dart';

const bingoCallsDefinition = ToolDefinition(
  id: 'bingo_calls',
  aliases: [ToolAlias('BingoCalls_bingo_calls')],
  titleKey: 'tool.bingo_calls',
  descriptionKey: 'bingo_calls.description',
  category: 'games',
  body: FormBody([]),
  keywords: ['bingo_calls.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Mecca Bingo',
      title: 'Bingo calls: complete list',
      sourceUrl: 'https://blog.meccabingo.com/bingo-calls-complete-list/',
    ),
  ],
);
