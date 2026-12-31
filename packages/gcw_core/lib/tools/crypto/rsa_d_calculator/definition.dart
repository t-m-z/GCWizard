/// RSA: privater Schlüssel d aus e, p und q: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaDCalculatorDefinition = ToolDefinition(
  id: 'rsa_d_calculator',
  aliases: [
    ToolAlias('rsa_d.calculator'),
    ToolAlias('RSADCalculator_rsa_d.calculator'),
  ],
  titleKey: 'tool.rsa_d_calculator',
  descriptionKey: 'rsa_d_calculator.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('public_key', 'rsa.public_key', TextFieldKind()),
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
