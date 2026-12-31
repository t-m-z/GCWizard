/// Bild spiegeln und drehen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Obergrenze der Eingabe (TOOL-056): 25 MiB, genug für Handyfotos.
const imageFlipRotateMaxBytes = 26214400;

const imageFlipRotateDefinition = ToolDefinition(
  id: 'image_fliprotate',
  aliases: [ToolAlias('ImageFlipRotate_image_fliprotate')],
  titleKey: 'tool.image_fliprotate',
  descriptionKey: 'image_fliprotate.description',
  category: 'images',
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'qr_code',
  ],
  body: FormBody([
    FieldSpec(
      'file',
      'image_fliprotate.file',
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
        maxBytes: imageFlipRotateMaxBytes,
      ),
    ),
    FieldSpec(
      'horizontal',
      'image_fliprotate.horizontal',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'vertical',
      'image_fliprotate.vertical',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'rotate',
      'image_fliprotate.rotate',
      ChoiceFieldKind([
        Choice('0', 'image_fliprotate.rotate_0'),
        Choice('90', 'image_fliprotate.rotate_90'),
        Choice('180', 'image_fliprotate.rotate_180'),
        Choice('270', 'image_fliprotate.rotate_270'),
      ]),
      defaultValue: '0',
    ),
  ]),
  keywords: ['image_fliprotate.keywords'],
);
