/// Ziffern und Sonderzeichen auf denselben Tasten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const keyboardNumbersDefinition = ToolDefinition(
  id: 'keyboard_numbers',
  aliases: [ToolAlias('KeyboardNumbers_keyboard_numbers')],
  titleKey: 'tool.keyboard_numbers',
  descriptionKey: 'keyboard_numbers.description',
  exampleKey: 'keyboard_numbers.example',
  category: 'science',
  codec: true,
  groups: ['group.keyboards'],
  body: FormBody([
    FieldSpec('input', 'keyboard_numbers.input', TextFieldKind()),
  ]),
  keywords: ['keyboard_numbers.keywords'],
);
