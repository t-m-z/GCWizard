/// Babylonische Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const babylonnumbersDefinition = ToolDefinition(
  id: 'babylonnumbers',
  aliases: [ToolAlias('BabylonNumbers_babylonnumbers')],
  titleKey: 'tool.babylonnumbers',
  descriptionKey: 'babylonnumbers.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: FormBody([
    FieldSpec('number', 'number_signs.number', TextFieldKind(), mode: 'encode'),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['babylonnumbers.keywords'],
);
