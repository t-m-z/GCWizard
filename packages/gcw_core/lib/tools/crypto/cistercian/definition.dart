/// Zahlen der Zisterzienser: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const cistercianDefinition = ToolDefinition(
  id: 'cistercian',
  aliases: [ToolAlias('CistercianNumbers_cistercian')],
  titleKey: 'tool.cistercian',
  descriptionKey: 'cistercian.description',
  exampleKey: 'cistercian.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.signs,
  body: FormBody([
    FieldSpec('input', 'cistercian.numbers', TextFieldKind(), mode: 'encode'),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['cistercian.keywords'],
);
