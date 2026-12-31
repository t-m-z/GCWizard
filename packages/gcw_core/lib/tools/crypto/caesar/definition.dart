/// Caesar-Chiffre: Metadaten (TOOL-002). Mit Schlüssel 13 (Startwert) liest man
/// die Hinweise in Geocache-Beschreibungen.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const caesarDefinition = ToolDefinition(
  id: 'caesar',
  aliases: [ToolAlias('Caesar_caesar')],
  titleKey: 'tool.caesar',
  descriptionKey: 'caesar.description',
  exampleKey: 'caesar.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'caesar.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'caesar.key', IntegerFieldKind(), defaultValue: 13),
  ]),
  keywords: ['caesar.keywords'],
);
