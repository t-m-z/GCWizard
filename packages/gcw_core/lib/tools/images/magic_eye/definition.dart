/// Magisches Auge (Autostereogramme): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const _extensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tif', 'tiff', 'webp'];
const _mimeTypes = [
  'image/jpeg',
  'image/png',
  'image/gif',
  'image/bmp',
  'image/tiff',
  'image/webp',
];

const magicEyeDefinition = ToolDefinition(
  id: 'magic_eye',
  aliases: [ToolAlias('MagicEyeSolver_magic_eye')],
  titleKey: 'tool.magic_eye',
  descriptionKey: 'magic_eye.description',
  category: 'images',
  codec: true,
  codecLabels: CodecLabels.read,
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
  ],
  body: FormBody([
    FieldSpec(
      'file',
      'magic_eye.file',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
    ),
    FieldSpec(
      'offset',
      'magic_eye.offset',
      IntegerFieldKind(min: 0, max: 100000),
      defaultValue: 0,
      mode: 'decode',
    ),
    FieldSpec(
      'texture',
      'magic_eye.texture',
      ChoiceFieldKind([
        Choice('color', 'magic_eye.texture_color'),
        Choice('gray', 'magic_eye.texture_gray'),
        Choice('image', 'magic_eye.texture_image'),
      ]),
      defaultValue: 'color',
      mode: 'encode',
    ),
    FieldSpec(
      'pattern',
      'magic_eye.pattern',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'seed',
      'seed.label',
      SeedFieldKind(),
      defaultValue: 1,
      mode: 'encode',
    ),
  ]),
  keywords: ['magic_eye.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Jérémie „piellardj“ Piellard',
      title: 'stereogram-solver',
      sourceUrl: 'https://web.archive.org/web/20240722204912/https://github.com/piellardj/stereogram-solver?tab=readme-ov-file',
      licenseType: ToolLicenseType.mit,
    ),
    ToolLicensePortedCode(
      author: 'machinewrapped',
      title: 'StereogrammerOS',
      sourceUrl: 'https://github.com/machinewrapped/StereogrammerOS',
    ),
  ],
);
