/// Kleinstes gemeinsames Vielfaches: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const lcmDefinition = ToolDefinition(
  id: 'lcm',
  aliases: [ToolAlias('LCM_lcm')],
  titleKey: 'tool.lcm',
  category: 'math',
  body: FormBody([
    FieldSpec('numbers', 'lcm.numbers', TextFieldKind(multiline: true)),
  ]),
  keywords: ['lcm.keywords'],
);
