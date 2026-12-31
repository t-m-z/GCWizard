/// Römische Zahlen mit und ohne Subtraktionsregel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const romanNumbersDefinition = ToolDefinition(
  id: 'romannumbers',
  aliases: [ToolAlias('RomanNumbers_romannumbers'), ToolAlias('roman')],
  titleKey: 'tool.romannumbers',
  descriptionKey: 'romannumbers.description',
  exampleKey: 'romannumbers.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.roman,
  body: FormBody([
    FieldSpec('input', 'romannumbers.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['romannumbers.keywords'],
);
