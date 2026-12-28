/// Zahlenfolgen: Metadaten als **Familie** (TOOL-013, TL-39, T4).
///
/// Die Felder gelten für jedes Mitglied. Die Abfrage `query` wählt zwischen
/// „n-te Zahl“ (`index`) und „Vorkommen suchen“ (`value`). Weil beides hier
/// einmal steht, bekommt jede neue Folge beide Abfragen ohne eigenen Code.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const numberSequencesDefinition = ToolDefinition(
  id: 'number_sequences',
  aliases: [
    ToolAlias('fibonacci_numbersequence_nth', {
      'member': 'fibonacci',
      'query': 'nth',
    }),
    ToolAlias('primes_numbersequence_nth', {
      'member': 'primes',
      'query': 'nth',
    }),
  ],
  titleKey: 'tool.number_sequences',
  category: 'numbers',
  body: FamilyBody(numberSequenceMembers, [
    FieldSpec(
      'query',
      'number_sequences.query',
      ChoiceFieldKind([
        Choice('nth', 'number_sequences.query_nth'),
        Choice('find', 'number_sequences.query_find'),
      ]),
      defaultValue: 'nth',
    ),
    FieldSpec(
      'index',
      'number_sequences.index',
      IntegerFieldKind(min: 0, max: 100000),
      defaultValue: 0,
    ),
    FieldSpec(
      'value',
      'number_sequences.value',
      IntegerFieldKind(),
      defaultValue: 0,
    ),
  ]),
  keywords: [
    'number_sequences.keywords',
  ], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.numbers'],
  order: 10,
);
