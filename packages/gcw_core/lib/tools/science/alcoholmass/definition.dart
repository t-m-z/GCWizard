/// Alkoholmenge: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const alcoholMassDefinition = ToolDefinition(
  id: 'alcoholmass',
  aliases: [ToolAlias('AlcoholMass_alcoholmass')],
  titleKey: 'tool.alcoholmass',
  descriptionKey: 'alcoholmass.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'calculate',
      'alcoholmass.calculate',
      ChoiceFieldKind([
        Choice('mass', 'alcoholmass.calculate_mass'),
        Choice('volume', 'alcoholmass.calculate_volume'),
        Choice('abv', 'alcoholmass.calculate_abv'),
      ]),
      defaultValue: 'mass',
    ),
    FieldSpec(
      'volume',
      'alcohol.volume',
      DecimalFieldKind(),
      defaultValue: 500.0,
      when: ShowWhen('calculate', {'mass', 'abv'}),
    ),
    FieldSpec(
      'volume_unit',
      'alcohol.volume_unit',
      UnitFieldKind(category: 'volume'),
      defaultValue: 'milliliter',
    ),
    FieldSpec(
      'abv',
      'alcohol.abv',
      DecimalFieldKind(),
      defaultValue: 5.0,
      when: ShowWhen('calculate', {'mass', 'volume'}),
    ),
    FieldSpec(
      'mass',
      'alcoholmass.mass',
      DecimalFieldKind(),
      defaultValue: 20.0,
      when: ShowWhen('calculate', {'volume', 'abv'}),
    ),
    FieldSpec(
      'mass_unit',
      'alcoholmass.mass_unit',
      UnitFieldKind(category: 'mass'),
      defaultValue: 'gram',
    ),
  ]),
  keywords: ['alcoholmass.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Blutalkoholkonzentration',
      sourceUrl: 'https://de.wikipedia.org/wiki/Blutalkoholkonzentration',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
