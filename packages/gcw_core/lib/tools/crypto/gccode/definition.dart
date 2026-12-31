/// GC-Code: Kennung eines Geocaches und interne Nummer: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gCCodeDefinition = ToolDefinition(
  id: 'gccode',
  aliases: [ToolAlias('GCCode_gccode')],
  titleKey: 'tool.gccode',
  descriptionKey: 'gccode.description',
  exampleKey: 'gccode.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'gccode.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['gccode.keywords'],
);
