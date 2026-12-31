/// LSB-Steganografie: Metadaten.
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

const steganoDefinition = ToolDefinition(
  id: 'stegano',
  aliases: [ToolAlias('Stegano_stegano')],
  titleKey: 'tool.stegano',
  descriptionKey: 'stegano.description',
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
      'file',
      'stegano.file',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
    ),
    FieldSpec(
      'message',
      'stegano.message',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec('key', 'stegano.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['stegano.keywords'],
);
