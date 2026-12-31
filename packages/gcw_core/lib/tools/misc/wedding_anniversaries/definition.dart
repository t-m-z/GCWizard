/// Namen der Hochzeitstage: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const weddingAnniversariesDefinition = ToolDefinition(
  id: 'wedding_anniversaries',
  aliases: [ToolAlias('WeddingAnniversaries_wedding_anniversaries')],
  titleKey: 'tool.wedding_anniversaries',
  descriptionKey: 'wedding_anniversaries.description',
  category: 'misc',
  body: FormBody([
    FieldSpec(
      'country',
      'wedding_anniversaries.country',
      ChoiceFieldKind([
        Choice('de', 'wedding_anniversaries.country_de'),
        Choice('uk', 'wedding_anniversaries.country_uk'),
        Choice('us', 'wedding_anniversaries.country_us'),
        Choice('nl', 'wedding_anniversaries.country_nl'),
        Choice('dk', 'wedding_anniversaries.country_dk'),
        Choice('se', 'wedding_anniversaries.country_se'),
        Choice('fr', 'wedding_anniversaries.country_fr'),
        Choice('it', 'wedding_anniversaries.country_it'),
        Choice('es', 'wedding_anniversaries.country_es'),
      ]),
      defaultValue: 'de',
    ),
  ]),
  keywords: ['wedding_anniversaries.keywords'],
);
