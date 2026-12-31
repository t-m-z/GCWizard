/// RSA: p und q aus N: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rsaPrimesCalculatorDefinition = ToolDefinition(
  id: 'rsa_primes_calculator',
  aliases: [
    ToolAlias('rsa_primes.calculator'),
    ToolAlias('RSAPrimesCalculator_rsa_primes.calculator'),
  ],
  titleKey: 'tool.rsa_primes_calculator',
  descriptionKey: 'rsa_primes_calculator.description',
  category: 'crypto',
  body: FormBody([FieldSpec('n', 'rsa.n', TextFieldKind())]),
  keywords: ['rsa.keywords', 'rsa_primes_calculator.keywords'],
);
