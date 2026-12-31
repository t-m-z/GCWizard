/// Visuelle Kryptografie: Metadaten.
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

const visualCryptographyDefinition = ToolDefinition(
  id: 'visual_cryptography',
  aliases: [ToolAlias('VisualCryptography_visual_cryptography')],
  titleKey: 'tool.visual_cryptography',
  descriptionKey: 'visual_cryptography.description',
  category: 'images',
  codec: true,
  codecLabels: CodecLabels.hide,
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
      'first',
      'visual_cryptography.first',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
      mode: 'decode',
    ),
    FieldSpec(
      'second',
      'visual_cryptography.second',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
      mode: 'decode',
    ),
    FieldSpec(
      'file',
      'visual_cryptography.file',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'key',
      'visual_cryptography.key',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'offset_x',
      'visual_cryptography.offset_x',
      IntegerFieldKind(min: -10000, max: 10000),
      defaultValue: 0,
    ),
    FieldSpec(
      'offset_y',
      'visual_cryptography.offset_y',
      IntegerFieldKind(min: -10000, max: 10000),
      defaultValue: 0,
    ),
    FieldSpec(
      'scale',
      'visual_cryptography.scale',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 100,
      mode: 'encode',
    ),
    FieldSpec(
      'pixel_size',
      'visual_cryptography.pixel_size',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
      mode: 'encode',
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['visual_cryptography.keywords'],
);
