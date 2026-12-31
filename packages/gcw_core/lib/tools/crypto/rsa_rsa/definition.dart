/// RSA mit kleinen Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaDefinition = ToolDefinition(
  id: 'rsa_rsa',
  aliases: [ToolAlias('RSA_rsa_rsa')],
  titleKey: 'tool.rsa_rsa',
  descriptionKey: 'rsa_rsa.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'rsa_rsa.input', TextFieldKind(multiline: true)),
    FieldSpec('public_key', 'rsa.public_key', TextFieldKind(), mode: 'encode'),
    FieldSpec(
      'private_key',
      'rsa.private_key',
      TextFieldKind(),
      mode: 'decode',
    ),
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
