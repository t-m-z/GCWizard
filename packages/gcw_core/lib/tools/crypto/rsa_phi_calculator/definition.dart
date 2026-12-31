/// RSA: φ(N) aus p und q: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaPhiCalculatorDefinition = ToolDefinition(
  id: 'rsa_phi_calculator',
  aliases: [
    ToolAlias('rsa_phi.calculator'),
    ToolAlias('RSAPhiCalculator_rsa_phi.calculator'),
  ],
  titleKey: 'tool.rsa_phi_calculator',
  descriptionKey: 'rsa_phi_calculator.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('prime_p', 'rsa.prime_p', TextFieldKind()),
    FieldSpec('prime_q', 'rsa.prime_q', TextFieldKind()),
  ]),
  keywords: ['rsa.keywords'],
);
