/// Ist eine Zahl prim: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primesIsPrimeDefinition = ToolDefinition(
  id: 'primes_isprime',
  aliases: [ToolAlias('IsPrime_primes_isprime')],
  titleKey: 'tool.primes_isprime',
  category: 'math',
  groups: ['group.primes'],
  body: FormBody([
    FieldSpec('number', 'primes_isprime.number', TextFieldKind()),
  ]),
  keywords: ['primes_isprime.keywords'],
);
