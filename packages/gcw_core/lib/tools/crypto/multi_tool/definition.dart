/// Multitool: Metadaten (TOOL-020). Welche Decoder es gibt, steht in
/// `members_data.dart`.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const multiToolDefinition = ToolDefinition(
  id: 'multi_tool',
  aliases: [
    ToolAlias('multidecoder'),
    ToolAlias('MultiDecoder_multidecoder'),
    ToolAlias('multitool'),
  ],
  titleKey: 'tool.multi_tool',
  descriptionKey: 'multi_tool.description',
  category: 'crypto',
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
  ],
  body: CustomBody(CustomKind.full, [
    FieldSpec('input', 'multi_tool.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'multi_tool.key', TextFieldKind(), defaultValue: ''),
    // Je Zeile ein Decoder mit seinen Einstellungen, zum Beispiel
    // `base base=base32`. Leer heißt: die Standardauswahl.
    FieldSpec(
      'decoders',
      'multi_tool.decoders',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    ellipsoidField,
  ]),
  keywords: ['multi_tool.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.letter_codes'],
  order: 90,
);
