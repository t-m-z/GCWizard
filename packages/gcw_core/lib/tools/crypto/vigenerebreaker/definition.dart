/// Vigenère ohne Schlüssel lösen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vigenereBreakerDefinition = ToolDefinition(
  id: 'vigenerebreaker',
  aliases: [ToolAlias('VigenereBreaker_vigenerebreaker')],
  titleKey: 'tool.vigenerebreaker',
  descriptionKey: 'vigenerebreaker.description',
  exampleKey: 'vigenerebreaker.example',
  category: 'crypto',
  runMode: RunMode.manual,
  body: FormBody([
    FieldSpec('input', 'vigenerebreaker.input', TextFieldKind(multiline: true)),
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
      'language',
      'vigenerebreaker.language',
      ChoiceFieldKind([
        Choice('de', 'vigenerebreaker.language_de'),
        Choice('en', 'vigenerebreaker.language_en'),
        Choice('fr', 'vigenerebreaker.language_fr'),
        Choice('es', 'vigenerebreaker.language_es'),
      ]),
      defaultValue: 'de',
    ),
    FieldSpec(
      'key_length_min',
      'vigenerebreaker.key_length_min',
      IntegerFieldKind(min: 2, max: 999),
      defaultValue: 3,
    ),
    FieldSpec(
      'key_length_max',
      'vigenerebreaker.key_length_max',
      IntegerFieldKind(min: 2, max: 999),
      defaultValue: 30,
    ),
  ]),
  keywords: ['vigenerebreaker.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Jens Guballa',
      title: 'Implementierung des Vigenère Solvers',
      sourceUrl: 'https://web.archive.org/web/20240414052702/https://guballa.de/bits-and-bytes/implementierung-des-vigenere-solvers',
    ),
  ],
);
