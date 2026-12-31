/// Zerlegung in Primfaktoren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primesIntegerFactorizationDefinition = ToolDefinition(
  id: 'primes_integerfactorization',
  aliases: [ToolAlias('IntegerFactorization_primes_integerfactorization')],
  titleKey: 'tool.primes_integerfactorization',
  descriptionKey: 'primes_integerfactorization.description',
  exampleKey: 'primes_integerfactorization.example',
  category: 'math',
  groups: ['group.primes'],
  body: FormBody([
    FieldSpec('number', 'primes_integerfactorization.number', TextFieldKind()),
  ]),
  keywords: ['primes_integerfactorization.keywords'],
);
