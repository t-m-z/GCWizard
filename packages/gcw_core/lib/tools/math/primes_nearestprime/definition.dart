/// Die nächstgelegene Primzahl: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primesNearestPrimeDefinition = ToolDefinition(
  id: 'primes_nearestprime',
  aliases: [ToolAlias('NearestPrime_primes_nearestprime')],
  titleKey: 'tool.primes_nearestprime',
  descriptionKey: 'primes_nearestprime.description',
  exampleKey: 'primes_nearestprime.example',
  category: 'math',
  groups: ['group.primes'],
  body: FormBody([
    FieldSpec('number', 'primes_nearestprime.number', TextFieldKind()),
  ]),
  keywords: ['primes_nearestprime.keywords'],
);
