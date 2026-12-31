/// Chiffrierscheibe: Metadaten (TOOL-002). Buchstaben ↔ Zahlen. Die Stellung der
/// Scheibe nennt man mit einem Buchstaben und seinem Wert.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const cipherWheelDefinition = ToolDefinition(
  id: 'cipherwheel',
  aliases: [ToolAlias('CipherWheel_cipherwheel')],
  titleKey: 'tool.cipherwheel',
  descriptionKey: 'cipherwheel.description',
  exampleKey: 'cipherwheel.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'cipherwheel.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'letter',
      'cipherwheel.letter',
      TextFieldKind(),
      defaultValue: 'A',
    ),
    FieldSpec(
      'value',
      'cipherwheel.value',
      IntegerFieldKind(min: 1, max: 26),
      defaultValue: 1,
    ),
  ]),
  keywords: ['cipherwheel.keywords'],
);
