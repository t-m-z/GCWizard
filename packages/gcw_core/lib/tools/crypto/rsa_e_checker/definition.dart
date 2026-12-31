/// RSA: Passt der Schlüssel e zu p und q: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaECheckerDefinition = ToolDefinition(
  id: 'rsa_e_checker',
  aliases: [ToolAlias('rsa_e.checker'), ToolAlias('RSAEChecker_rsa_e.checker')],
  titleKey: 'tool.rsa_e_checker',
  descriptionKey: 'rsa_e_checker.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('public_key', 'rsa.public_key', TextFieldKind()),
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
