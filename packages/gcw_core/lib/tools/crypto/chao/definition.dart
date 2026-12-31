/// Chaocipher: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const chaoDefinition = ToolDefinition(
  id: 'chao',
  aliases: [ToolAlias('Chao_chao')],
  titleKey: 'tool.chao',
  descriptionKey: 'chao.description',
  exampleKey: 'chao.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'chao.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'cipher_alphabet',
      'chao.cipher_alphabet',
      ChoiceFieldKind([
        Choice('az', 'chao.cipher_alphabet_az'),
        Choice('za', 'chao.cipher_alphabet_za'),
        Choice('custom', 'chao.cipher_alphabet_custom'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'cipher_alphabet_custom',
      'chao.cipher_alphabet_custom',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('cipher_alphabet', {'custom'}),
    ),
    FieldSpec(
      'plain_alphabet',
      'chao.plain_alphabet',
      ChoiceFieldKind([
        Choice('az', 'chao.plain_alphabet_az'),
        Choice('za', 'chao.plain_alphabet_za'),
        Choice('custom', 'chao.plain_alphabet_custom'),
      ]),
      defaultValue: 'az',
    ),
    FieldSpec(
      'plain_alphabet_custom',
      'chao.plain_alphabet_custom',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('plain_alphabet', {'custom'}),
    ),
  ]),
  keywords: ['chao.keywords'],
);
