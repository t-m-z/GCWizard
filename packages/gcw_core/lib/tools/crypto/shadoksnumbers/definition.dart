/// Zahlen der Schadoks: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const shadoksnumbersDefinition = ToolDefinition(
  id: 'shadoksnumbers',
  aliases: [ToolAlias('ShadoksNumbers_shadoksnumbers')],
  titleKey: 'tool.shadoksnumbers',
  descriptionKey: 'shadoksnumbers.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: FormBody([
    FieldSpec('number', 'number_signs.number', TextFieldKind(), mode: 'encode'),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['shadoksnumbers.keywords'],
);
