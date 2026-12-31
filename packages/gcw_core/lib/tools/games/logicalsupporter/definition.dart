/// Logikrätsel-Helfer: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const logicalsupporterDefinition = ToolDefinition(
  id: 'logicalsupporter',
  aliases: [ToolAlias('LogicalSupporter_logicalsupporter')],
  titleKey: 'tool.logicalsupporter',
  descriptionKey: 'logicalsupporter.description',
  category: 'games',
  body: FormBody([
    FieldSpec(
      'categories',
      'logicalsupporter.categories',
      IntegerFieldKind(min: 2, max: 10),
      defaultValue: 4,
    ),
    FieldSpec(
      'items',
      'logicalsupporter.items',
      IntegerFieldKind(min: 2, max: 15),
      defaultValue: 5,
    ),
    FieldSpec(
      'names',
      'logicalsupporter.names',
      TextFieldKind(multiline: true),
      defaultValue:
          'Steffi, George, Barack, Carla, Roger\n'
          'Cambridge, Obama, Graf, Federer, Bruni\n'
          '1969, 2013, 1961, 1967, 1981\n'
          'CH, UK, D, USA, F',
    ),
    FieldSpec(
      'relations',
      'logicalsupporter.relations',
      BoardFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'file',
      'logicalsupporter.file',
      FileFieldKind(
        extensions: ['json', 'txt'],
        mimeTypes: ['application/json', 'text/plain'],
        maxBytes: 1048576,
        optional: true,
      ),
    ),
  ]),
  keywords: ['logicalsupporter.keywords'],
);
