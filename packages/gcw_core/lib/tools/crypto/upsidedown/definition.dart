/// Text auf dem Kopf: Zeichen drehen und Reihenfolge umkehren: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const upsideDownDefinition = ToolDefinition(
  id: 'upsidedown',
  aliases: [ToolAlias('UpsideDown_upsidedown')],
  titleKey: 'tool.upsidedown',
  descriptionKey: 'upsidedown.description',
  exampleKey: 'upsidedown.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'upsidedown.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['upsidedown.keywords'],
);
