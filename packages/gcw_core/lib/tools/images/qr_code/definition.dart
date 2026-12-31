/// QR-Code: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const qrCodeDefinition = ToolDefinition(
  id: 'qr_code',
  aliases: [ToolAlias('QrCode_qr_code')],
  titleKey: 'tool.qr_code',
  descriptionKey: 'qr_code.description',
  category: 'images',
  codec: true,
  codecLabels: CodecLabels.read,
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
  ],
  body: FormBody([
    FieldSpec(
      'input',
      'qr_code.input',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'level',
      'qr_code.level',
      ChoiceFieldKind([
        Choice('low', 'qr_code.level_low'),
        Choice('medium', 'qr_code.level_medium'),
        Choice('quartile', 'qr_code.level_quartile'),
        Choice('high', 'qr_code.level_high'),
      ]),
      defaultValue: 'low',
      mode: 'encode',
    ),
    FieldSpec(
      'version',
      'qr_code.version',
      IntegerFieldKind(min: 1, max: 40),
      defaultValue: 1,
      mode: 'encode',
    ),
    FieldSpec(
      'module_size',
      'qr_code.module_size',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 5,
      mode: 'encode',
    ),
    FieldSpec(
      'file',
      'qr_code.file',
      FileFieldKind(
        extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tif', 'tiff', 'webp'],
        mimeTypes: [
          'image/jpeg',
          'image/png',
          'image/gif',
          'image/bmp',
          'image/tiff',
          'image/webp',
        ],
        maxBytes: 26214400,
      ),
      mode: 'decode',
    ),
  ]),
  keywords: ['qr_code.keywords'],
);
