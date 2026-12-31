/// RSA: N aus p und q: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaNCalculatorDefinition = ToolDefinition(
  id: 'rsa_n_calculator',
  aliases: [
    ToolAlias('rsa_n.calculator'),
    ToolAlias('RSANCalculator_rsa_n.calculator'),
  ],
  titleKey: 'tool.rsa_n_calculator',
  descriptionKey: 'rsa_n_calculator.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
