/// ROT-123: Der erste Buchstabe wandert um 1, der zweite um 2: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rot123Definition = ToolDefinition(
  id: 'rotation_rot123',
  aliases: [ToolAlias('Rot123_rotation_rot123')],
  titleKey: 'tool.rotation_rot123',
  descriptionKey: 'rotation_rot123.description',
  exampleKey: 'rotation_rot123.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'rotation_rot123.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['rotation_rot123.keywords'],
);
