/// Klaviertasten, ihre Namen und Frequenzen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pianoDefinition = ToolDefinition(
  id: 'piano',
  aliases: [ToolAlias('Piano_piano')],
  titleKey: 'tool.piano',
  descriptionKey: 'piano.description',
  exampleKey: 'piano.example',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'by',
      'piano.by',
      ChoiceFieldKind([
        Choice('number', 'piano.by_number'),
        Choice('frequency', 'piano.by_frequency'),
        Choice('scientific', 'piano.by_scientific'),
        Choice('helmholtz', 'piano.by_helmholtz'),
        Choice('german', 'piano.by_german'),
        Choice('italian', 'piano.by_italian'),
        Choice('midi', 'piano.by_midi'),
      ]),
      defaultValue: 'number',
    ),
    FieldSpec('value', 'piano.value', TextFieldKind(), defaultValue: '*'),
    FieldSpec(
      'color',
      'piano.color',
      ChoiceFieldKind([
        Choice('all', 'piano.color_all'),
        Choice('white', 'piano.color_white'),
        Choice('black', 'piano.color_black'),
      ]),
      defaultValue: 'all',
    ),
    FieldSpec(
      'middle_c',
      'piano.middle_c',
      ChoiceFieldKind([
        Choice('c4', 'piano.middle_c_c4'),
        Choice('c3', 'piano.middle_c_c3'),
        Choice('c5', 'piano.middle_c_c5'),
      ]),
      defaultValue: 'c4',
    ),
  ]),
  keywords: ['piano.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Frequenzen der gleichstufigen Stimmung',
      sourceUrl: 'https://de.wikipedia.org/wiki/Frequenzen_der_gleichstufigen_Stimmung',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Piano key frequencies',
      sourceUrl: 'https://en.wikipedia.org/wiki/Piano_key_frequencies',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
