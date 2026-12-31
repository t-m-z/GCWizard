/// Bild strecken und stauchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const imageStretchShrinkDefinition = ToolDefinition(
  id: 'image_stretchshrink',
  aliases: [ToolAlias('ImageStretchShrink_image_stretchshrink')],
  titleKey: 'tool.image_stretchshrink',
  descriptionKey: 'image_stretchshrink.description',
  category: 'images',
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
      'image_stretchshrink.file',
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
    ),
    FieldSpec(
      'width',
      'image_stretchshrink.width',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 100,
    ),
    FieldSpec(
      'height',
      'image_stretchshrink.height',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 100,
    ),
  ]),
  keywords: ['image_stretchshrink.keywords'],
);
