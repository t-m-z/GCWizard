/// Vigenère-Chiffre: Metadaten. Autokey war in der alten App ein eigenes Tool,
/// hier ist es eine Variante.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vigenereDefinition = ToolDefinition(
  id: 'vigenere',
  aliases: [
    ToolAlias('Vigenere_vigenere'),
    ToolAlias('autokey', {'variant': 'autokey'}),
    ToolAlias('Autokey_autokey', {'variant': 'autokey'}),
  ],
  titleKey: 'tool.vigenere',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'vigenere.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'vigenere.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'variant',
      'vigenere.variant',
      ChoiceFieldKind([
        Choice('repeat', 'vigenere.variant_repeat'),
        Choice('repeat_all', 'vigenere.variant_repeat_all'),
        Choice('autokey', 'vigenere.variant_autokey'),
      ]),
      defaultValue: 'repeat',
    ),
    FieldSpec(
      'first_value',
      'vigenere.first_value',
      IntegerFieldKind(min: -999999, max: 999999),
      defaultValue: 0,
    ),
    FieldSpec(
      'alphabet',
      'vigenere.alphabet',
      ChoiceFieldKind([
        Choice('az', 'vigenere.alphabet_az'),
        Choice('de', 'vigenere.alphabet_de'),
        Choice('da', 'vigenere.alphabet_da'),
        Choice('en', 'vigenere.alphabet_en'),
        Choice('fr', 'vigenere.alphabet_fr'),
        Choice('pl', 'vigenere.alphabet_pl'),
        Choice('es', 'vigenere.alphabet_es'),
        Choice('el', 'vigenere.alphabet_el'),
        Choice('el_accents', 'vigenere.alphabet_el_accents'),
        Choice('ru', 'vigenere.alphabet_ru'),
        Choice('custom', 'vigenere.alphabet_custom'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'custom_alphabet',
      'vigenere.custom_alphabet',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['vigenere.keywords'],
);
