/// Chronogramm: römische Zahlzeichen in einem Text: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const chronogramDefinition = ToolDefinition(
  id: 'chronogram',
  aliases: [ToolAlias('Chronogram_chronogram')],
  titleKey: 'tool.chronogram',
  descriptionKey: 'chronogram.description',
  exampleKey: 'chronogram.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'chronogram.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'ju_to_iv',
      'chronogram.ju_to_iv',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'y_to_ii',
      'chronogram.y_to_ii',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'w_to_vv',
      'chronogram.w_to_vv',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['chronogram.keywords'],
);
