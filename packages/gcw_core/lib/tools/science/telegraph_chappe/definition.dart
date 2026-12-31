/// Flügeltelegraf von Claude Chappe (Frankreich, 1792): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const chappeTelegraphDefinition = ToolDefinition(
  id: 'telegraph_chappe',
  aliases: [ToolAlias('ChappeTelegraph_telegraph_chappe')],
  titleKey: 'tool.telegraph_chappe',
  descriptionKey: 'telegraph_chappe.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'code',
      'telegraph_chappe.code',
      ChoiceFieldKind([
        Choice('digits', 'telegraph_chappe.digits'),
        Choice('numbers', 'telegraph_chappe.numbers'),
        Choice('ascii', 'telegraph_chappe.ascii'),
        Choice('alphabet', 'telegraph_chappe.alphabet'),
      ]),
      defaultValue: 'digits',
    ),
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'segments',
      'telegraph.signs',
      DisplayFieldKind(),
      mode: 'decode',
    ),
  ]),
  keywords: ['telegraph_chappe.keywords'],
);
