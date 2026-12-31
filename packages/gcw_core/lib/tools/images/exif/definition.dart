/// Metadaten von Bildern: Metadaten des Tools.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const exifDefinition = ToolDefinition(
  id: 'exif',
  aliases: [ToolAlias('ExifReader_exif')],
  titleKey: 'tool.exif',
  descriptionKey: 'exif.description',
  category: 'images',
  opensTools: [
    'coords_openmap',
    'hex_dump',
    'hiddendata',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
  ],
  body: FormBody([
    FieldSpec(
      'file',
      'exif.file',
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
        maxBytes: 52428800,
      ),
    ),
  ]),
  keywords: ['exif.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'bigflood',
      title: 'dartexif',
      sourceUrl: 'https://pub.dev/packages/exif',
      licenseType: ToolLicenseType.mit,
    ),
  ],
);
