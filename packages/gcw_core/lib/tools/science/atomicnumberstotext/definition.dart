/// Elementsymbole und Ordnungszahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const atomicnumberstotextDefinition = ToolDefinition(
  id: 'atomicnumberstotext',
  aliases: [ToolAlias('AtomicNumbersToText_atomicnumberstotext')],
  titleKey: 'tool.atomicnumberstotext',
  descriptionKey: 'atomicnumberstotext.description',
  exampleKey: 'atomicnumberstotext.example',
  category: 'science',
  codec: true,
  codecLabels: CodecLabels.elements,
  groups: ['group.periodic_table'],
  body: FormBody([
    FieldSpec(
      'table',
      'atomicnumberstotext.table',
      ChoiceFieldKind([
        Choice('elements', 'atomicnumberstotext.table_elements'),
        Choice('geocaching', 'atomicnumberstotext.table_geocaching'),
      ]),
      defaultValue: 'elements',
    ),
    FieldSpec(
      'text',
      'atomicnumberstotext.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'numbers',
      'atomicnumberstotext.numbers',
      TextFieldKind(multiline: true),
      mode: 'decode',
    ),
  ]),
  keywords: ['atomicnumberstotext.keywords'],
);
