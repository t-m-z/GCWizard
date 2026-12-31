/// ROT-X: alle Buchstaben wandern um denselben Wert: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rotationGeneralDefinition = ToolDefinition(
  id: 'rotation_general',
  aliases: [
    ToolAlias('RotationGeneral_rotation_general'),
    ToolAlias('rot'),
    ToolAlias('rotx'),
  ],
  titleKey: 'tool.rotation_general',
  descriptionKey: 'rotation_general.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec(
      'input',
      'rotation_general.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'key',
      'rotation_general.key',
      IntegerFieldKind(min: -999999, max: 999999),
      defaultValue: 13,
    ),
    lettersField,
    customLettersField,
  ]),
  keywords: ['rotation_general.keywords'],
);
