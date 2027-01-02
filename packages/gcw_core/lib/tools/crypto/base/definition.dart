/// Base-Kodierungen: Metadaten einer Familie (TOOL-013). Base64 ist ein eigenes
/// Tool.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const baseDefinition = ToolDefinition(
  id: 'base',
  aliases: [
    ToolAlias('base16', {'member': 'base16'}),
    ToolAlias('Base16_base_base16', {'member': 'base16'}),
    ToolAlias('base32', {'member': 'base32'}),
    ToolAlias('Base32_base_base32', {'member': 'base32'}),
    ToolAlias('base58', {'member': 'base58'}),
    ToolAlias('Base58_base_base58', {'member': 'base58'}),
    ToolAlias('base85', {'member': 'base85'}),
    ToolAlias('Base85_base_base85', {'member': 'base85'}),
    ToolAlias('base91', {'member': 'base91'}),
    ToolAlias('Base91_base_base91', {'member': 'base91'}),
    ToolAlias('base122', {'member': 'base122'}),
    ToolAlias('Base122_base_base122', {'member': 'base122'}),
  ],
  titleKey: 'tool.base',
  descriptionKey: 'base.description',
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
  body: FamilyBody(
    [
      Choice(
        'base16',
        'member.base_base16',
        descriptionKey: 'member.base_base16.description',
        exampleKey: 'member.base_base16.example',
        keywords: ['base.base16.keywords'],
      ),
      Choice(
        'base32',
        'member.base_base32',
        descriptionKey: 'member.base_base32.description',
        exampleKey: 'member.base_base32.example',
        keywords: ['base.base32.keywords'],
      ),
      Choice(
        'base58',
        'member.base_base58',
        descriptionKey: 'member.base_base58.description',
        exampleKey: 'member.base_base58.example',
        keywords: ['base.base58.keywords'],
      ),
      Choice(
        'base85',
        'member.base_base85',
        descriptionKey: 'member.base_base85.description',
        exampleKey: 'member.base_base85.example',
        keywords: ['base.base85.keywords'],
      ),
      Choice(
        'base91',
        'member.base_base91',
        descriptionKey: 'member.base_base91.description',
        exampleKey: 'member.base_base91.example',
        keywords: ['base.base91.keywords'],
      ),
      Choice(
        'base122',
        'member.base_base122',
        descriptionKey: 'member.base_base122.description',
        exampleKey: 'member.base_base122.example',
        keywords: ['base.base122.keywords'],
      ),
    ],
    [FieldSpec('input', 'base.input', TextFieldKind(multiline: true))],
  ),
  keywords: ['base.keywords'],
);
