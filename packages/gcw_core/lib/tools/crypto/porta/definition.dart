/// Porta-Chiffre: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const portaDefinition = ToolDefinition(
  id: 'porta',
  aliases: [ToolAlias('Porta_porta')],
  titleKey: 'tool.porta',
  descriptionKey: 'porta.description',
  exampleKey: 'porta.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'porta.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'porta.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'alphabet',
      'porta.alphabet',
      ChoiceFieldKind([
        Choice('26', 'porta.alphabet_26'),
        Choice('22', 'porta.alphabet_22'),
      ]),
      defaultValue: '26',
    ),
    FieldSpec(
      'table',
      'porta.table',
      ChoiceFieldKind([
        Choice('original', 'porta.table_original'),
        Choice('reverse', 'porta.table_reverse'),
      ]),
      defaultValue: 'original',
    ),
  ]),
  keywords: ['porta.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Didier Müller',
      title: 'Le chiffre da Porta',
      sourceUrl: 'https://web.archive.org/web/20240726132205/https://www.apprendre-en-ligne.net/crypto/porta/index.html',
      year: 2021,
      month: 1,
      day: 24,
    ),
  ],
);
