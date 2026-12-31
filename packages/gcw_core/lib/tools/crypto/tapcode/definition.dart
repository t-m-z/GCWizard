/// Klopfcode: Polybios-Quadrat mit C und K auf einem Feld: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tapCodeDefinition = ToolDefinition(
  id: 'tapcode',
  aliases: [ToolAlias('TapCode_tapcode')],
  titleKey: 'tool.tapcode',
  descriptionKey: 'tapcode.description',
  exampleKey: 'tapcode.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'tapcode.input', TextFieldKind(multiline: true)),
    squareMergeField,
  ]),
  keywords: ['tapcode.keywords'],
);
