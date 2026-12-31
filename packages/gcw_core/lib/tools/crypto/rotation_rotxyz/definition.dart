/// ROT-XYZ: jeder Buchstabe wandert um einen anderen Wert: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rotXyzDefinition = ToolDefinition(
  id: 'rotation_rotxyz',
  aliases: [ToolAlias('RotXYZ_rotation_rotxyz')],
  titleKey: 'tool.rotation_rotxyz',
  descriptionKey: 'rotation_rotxyz.description',
  exampleKey: 'rotation_rotxyz.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'rotation_rotxyz.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'rotation_rotxyz.key', TextFieldKind(), defaultValue: ''),
    lettersField,
    customLettersField,
  ]),
  keywords: ['rotation_rotxyz.keywords'],
);
