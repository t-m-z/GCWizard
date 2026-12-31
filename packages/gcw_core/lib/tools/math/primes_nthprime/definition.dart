/// Die n-te Primzahl: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primesNthPrimeDefinition = ToolDefinition(
  id: 'primes_nthprime',
  aliases: [ToolAlias('NthPrime_primes_nthprime')],
  titleKey: 'tool.primes_nthprime',
  descriptionKey: 'primes_nthprime.description',
  exampleKey: 'primes_nthprime.example',
  category: 'math',
  groups: ['group.primes'],
  body: FormBody([
    FieldSpec(
      'position',
      'primes_nthprime.position',
      IntegerFieldKind(min: 1, max: 78499),
      defaultValue: 1,
    ),
  ]),
  keywords: ['primes_nthprime.keywords'],
);
