/// Abaddon-Code: Metadaten (TOOL-002). Je Buchstabe drei
/// Zeichen aus ¥, µ und þ; statt dieser drei gehen auch andere.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const abaddonDefinition = ToolDefinition(
  id: 'abaddon',
  aliases: [ToolAlias('Abaddon_abaddon')],
  titleKey: 'tool.abaddon',
  descriptionKey: 'abaddon.description',
  exampleKey: 'abaddon.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'abaddon.input', TextFieldKind(multiline: true)),
    FieldSpec('yen', 'abaddon.yen', TextFieldKind(), defaultValue: '¥'),
    FieldSpec('my', 'abaddon.my', TextFieldKind(), defaultValue: 'µ'),
    FieldSpec('thorn', 'abaddon.thorn', TextFieldKind(), defaultValue: 'þ'),
  ]),
  keywords: ['abaddon.keywords'],
);
