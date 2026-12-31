/// Homophone Chiffre: mehrere Zahlen je Buchstabe: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const homophoneDefinition = ToolDefinition(
  id: 'homophone',
  aliases: [ToolAlias('Homophone_homophone')],
  titleKey: 'tool.homophone',
  descriptionKey: 'homophone.description',
  exampleKey: 'homophone.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'homophone.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'key_type',
      'homophone.key_type',
      ChoiceFieldKind([
        Choice('generated', 'homophone.key_type_generated'),
        Choice('list', 'homophone.key_type_list'),
        Choice('map', 'homophone.key_type_map'),
      ]),
      defaultValue: 'generated',
    ),
    FieldSpec(
      'alphabet',
      'homophone.alphabet',
      ChoiceFieldKind([
        Choice('de', 'homophone.alphabet_de'),
        Choice('en', 'homophone.alphabet_en'),
        Choice('es', 'homophone.alphabet_es'),
        Choice('pl', 'homophone.alphabet_pl'),
        Choice('el', 'homophone.alphabet_el'),
        Choice('el_accents', 'homophone.alphabet_el_accents'),
        Choice('ru', 'homophone.alphabet_ru'),
      ]),
      defaultValue: 'de',
      when: ShowWhen('key_type', {'generated', 'list'}),
    ),
    FieldSpec(
      'rotation',
      'homophone.rotation',
      IntegerFieldKind(min: 0, max: 999999),
      defaultValue: 1,
      when: ShowWhen('key_type', {'generated'}),
    ),
    FieldSpec(
      'multiplier',
      'homophone.multiplier',
      IntegerFieldKind(min: 1, max: 99),
      defaultValue: 1,
      when: ShowWhen('key_type', {'generated'}),
    ),
    FieldSpec(
      'key',
      'homophone.key',
      TextFieldKind(multiline: true),
      defaultValue: '',
      when: ShowWhen('key_type', {'list', 'map'}),
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['homophone.keywords'],
);
