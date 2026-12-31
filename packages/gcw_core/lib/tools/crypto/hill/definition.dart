/// Hill-Chiffre: Buchstabengruppen mal Schlüsselmatrix: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hillDefinition = ToolDefinition(
  id: 'hill',
  aliases: [ToolAlias('Hill_hill')],
  titleKey: 'tool.hill',
  descriptionKey: 'hill.description',
  exampleKey: 'hill.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'hill.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'hill.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'size',
      'hill.size',
      IntegerFieldKind(min: 2, max: 10),
      defaultValue: 2,
    ),
    FieldSpec(
      'alphabet',
      'hill.alphabet',
      TextFieldKind(),
      defaultValue: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    ),
    FieldSpec('fill', 'hill.fill', TextFieldKind(), defaultValue: 'X'),
  ]),
  keywords: ['hill.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Rajput-Ji',
      title: 'Hill-Chiffre',
      sourceUrl: 'https://web.archive.org/web/20201030134340/https://www.geeksforgeeks.org/hill-cipher/',
    ),
  ],
);
