/// Look-and-say mit beliebigem Text: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const lookAndSayTextDefinition = ToolDefinition(
  id: 'look_and_say',
  aliases: [ToolAlias('LookAndSayText_look_and_say')],
  titleKey: 'tool.look_and_say',
  descriptionKey: 'look_and_say.description',
  exampleKey: 'look_and_say.example',
  category: 'numbers',
  codec: true,
  codecLabels: CodecLabels.steps,
  groups: ['group.numbers'],
  body: FormBody([
    FieldSpec('input', 'look_and_say.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'count',
      'look_and_say.count',
      IntegerFieldKind(min: 1, max: 30),
      defaultValue: 1,
      mode: 'encode',
    ),
    FieldSpec(
      'ignore_spaces',
      'look_and_say.ignore_spaces',
      FlagFieldKind(),
      defaultValue: true,
    ),
  ]),
  keywords: ['look_and_say.keywords'],
);
