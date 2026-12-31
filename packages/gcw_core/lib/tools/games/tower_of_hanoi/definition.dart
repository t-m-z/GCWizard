/// Züge der Türme von Hanoi: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const towerOfHanoiDefinition = ToolDefinition(
  id: 'tower_of_hanoi',
  aliases: [ToolAlias('TowerOfHanoi_tower_of_hanoi')],
  titleKey: 'tool.tower_of_hanoi',
  descriptionKey: 'tower_of_hanoi.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'discs',
      'tower_of_hanoi.discs',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 3,
    ),
  ]),
  keywords: ['tower_of_hanoi.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Manish Bhojasia',
      title: 'Tower of Hanoi Program in C#',
      sourceUrl: 'https://web.archive.org/web/20170504070744/https://www.sanfoundry.com/csharp-program-tower-of-hanoi/',
    ),
  ],
);
