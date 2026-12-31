/// Maya-Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const mayanumbersDefinition = ToolDefinition(
  id: 'mayanumbers',
  aliases: [ToolAlias('MayaNumbers_mayanumbers')],
  titleKey: 'tool.mayanumbers',
  descriptionKey: 'mayanumbers.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: FormBody([
    FieldSpec('number', 'number_signs.number', TextFieldKind(), mode: 'encode'),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['mayanumbers.keywords'],
);
