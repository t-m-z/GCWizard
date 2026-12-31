/// Base64: Metadaten. Ein Codec mit zwei **verschiedenen** Richtungen.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const base64Definition = ToolDefinition(
  id: 'base64',
  aliases: [ToolAlias('base_base64'), ToolAlias('Base64_base_base64')],
  titleKey: 'tool.base64',
  descriptionKey: 'base64.description',
  exampleKey: 'base64.example',
  category: 'crypto',
  codec: true,
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
    'waveform',
    'wherigo',
  ],
  body: FormBody([
    FieldSpec('input', 'base64.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['base64.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.letter_codes'],
  order: 30,
);
