/// Blutalkohol: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bloodAlcoholContentDefinition = ToolDefinition(
  id: 'bloodalcoholcontent',
  aliases: [ToolAlias('BloodAlcoholContent_bloodalcoholcontent')],
  titleKey: 'tool.bloodalcoholcontent',
  descriptionKey: 'bloodalcoholcontent.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'volume',
      'alcohol.volume',
      DecimalFieldKind(),
      defaultValue: 500.0,
    ),
    FieldSpec(
      'volume_unit',
      'alcohol.volume_unit',
      UnitFieldKind(category: 'volume'),
      defaultValue: 'milliliter',
    ),
    FieldSpec('abv', 'alcohol.abv', DecimalFieldKind(), defaultValue: 5.0),
    FieldSpec(
      'person',
      'bloodalcoholcontent.person',
      ChoiceFieldKind([
        Choice('men', 'bloodalcoholcontent.person_men'),
        Choice('women', 'bloodalcoholcontent.person_women'),
        Choice('children', 'bloodalcoholcontent.person_children'),
      ]),
      defaultValue: 'men',
    ),
    FieldSpec(
      'weight',
      'bloodalcoholcontent.weight',
      DecimalFieldKind(),
      defaultValue: 80.0,
    ),
    FieldSpec(
      'weight_unit',
      'bloodalcoholcontent.weight_unit',
      UnitFieldKind(category: 'mass'),
      defaultValue: 'kilogram',
    ),
    FieldSpec(
      'height',
      'bloodalcoholcontent.height',
      DecimalFieldKind(),
      defaultValue: 180.0,
      when: ShowWhen('person', {'men', 'women'}),
    ),
    FieldSpec(
      'height_unit',
      'bloodalcoholcontent.height_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'centimeter',
      when: ShowWhen('person', {'men', 'women'}),
    ),
    FieldSpec(
      'age',
      'bloodalcoholcontent.age',
      IntegerFieldKind(min: 0, max: 150),
      defaultValue: 40,
      when: ShowWhen('person', {'men', 'women'}),
    ),
  ]),
  keywords: ['bloodalcoholcontent.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Blutalkoholkonzentration',
      sourceUrl: 'https://de.wikipedia.org/wiki/Blutalkoholkonzentration',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
