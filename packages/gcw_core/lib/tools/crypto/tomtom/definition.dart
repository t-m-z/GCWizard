/// TomTom-Code: Buchstaben aus schrägen Strichen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tomTomDefinition = ToolDefinition(
  id: 'tomtom',
  aliases: [ToolAlias('TomTom_tomtom')],
  titleKey: 'tool.tomtom',
  descriptionKey: 'tomtom.description',
  exampleKey: 'tomtom.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'tomtom.input', TextFieldKind(multiline: true)),
    FieldSpec('slash', 'tomtom.slash', TextFieldKind(), defaultValue: '/'),
    FieldSpec(
      'backslash',
      'tomtom.backslash',
      TextFieldKind(),
      defaultValue: r'\',
    ),
  ]),
  keywords: ['tomtom.keywords'],
);
