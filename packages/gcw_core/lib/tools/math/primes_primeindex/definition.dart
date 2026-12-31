/// Die wievielte Primzahl eine Zahl ist: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primesPrimeIndexDefinition = ToolDefinition(
  id: 'primes_primeindex',
  aliases: [ToolAlias('PrimeIndex_primes_primeindex')],
  titleKey: 'tool.primes_primeindex',
  descriptionKey: 'primes_primeindex.description',
  exampleKey: 'primes_primeindex.example',
  category: 'math',
  groups: ['group.primes'],
  body: FormBody([
    FieldSpec(
      'number',
      'primes_primeindex.number',
      IntegerFieldKind(min: 1, max: 1000003),
      defaultValue: 2,
    ),
  ]),
  keywords: ['primes_primeindex.keywords'],
);
