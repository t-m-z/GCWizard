/// RSA: Passt der Schlüssel d zu p und q: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaDCheckerDefinition = ToolDefinition(
  id: 'rsa_d_checker',
  aliases: [ToolAlias('rsa_d.checker'), ToolAlias('RSADChecker_rsa_d.checker')],
  titleKey: 'tool.rsa_d_checker',
  descriptionKey: 'rsa_d_checker.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('private_key', 'rsa.private_key', TextFieldKind()),
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
