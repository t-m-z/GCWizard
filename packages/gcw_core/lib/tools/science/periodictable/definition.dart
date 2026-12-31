/// Periodensystem der Elemente: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const periodictableDefinition = ToolDefinition(
  id: 'periodictable',
  aliases: [ToolAlias('PeriodicTable_periodictable')],
  titleKey: 'tool.periodictable',
  descriptionKey: 'periodictable.description',
  category: 'science',
  groups: ['group.periodic_table'],
  body: FormBody([
    FieldSpec(
      'element',
      'periodictable.element',
      BoardFieldKind(),
      defaultValue: 'H',
    ),
  ]),
  keywords: ['periodictable.keywords'],
);
