/// Ragbaby-Chiffre: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ragbabyDefinition = ToolDefinition(
  id: 'ragbaby',
  aliases: [ToolAlias('Ragbaby_ragbaby')],
  titleKey: 'tool.ragbaby',
  descriptionKey: 'ragbaby.description',
  exampleKey: 'ragbaby.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'ragbaby.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'ragbaby.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'alphabet',
      'ragbaby.alphabet',
      ChoiceFieldKind([
        Choice('24', 'ragbaby.alphabet_24'),
        Choice('26', 'ragbaby.alphabet_26'),
        Choice('36', 'ragbaby.alphabet_36'),
      ]),
      defaultValue: '24',
    ),
  ]),
  keywords: ['ragbaby.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Lionel',
      title: 'Ragbaby Cipher Young Tyros',
      sourceUrl: 'https://web.archive.org/web/20240415085406/https://youngtyros.com/2023/02/19/ragbaby-cipher/',
      year: 2023,
      month: 2,
      day: 24,
    ),
  ],
);
