/// Zalgo-Text: jedes Zeichen mit vielen Akzenten überladen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const zalgoTextDefinition = ToolDefinition(
  id: 'zalgo_text',
  aliases: [ToolAlias('ZalgoText_zalgo_text')],
  titleKey: 'tool.zalgo_text',
  descriptionKey: 'zalgo_text.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'zalgo_text.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'intensity',
      'zalgo_text.intensity',
      IntegerFieldKind(min: 1, max: 200),
      defaultValue: 50,
      mode: 'encode',
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['zalgo_text.keywords'],
);
