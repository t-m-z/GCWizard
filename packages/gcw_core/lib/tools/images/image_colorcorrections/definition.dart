/// Farbkorrektur: Metadaten.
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

const imageColorcorrectionsDefinition = ToolDefinition(
  id: 'image_colorcorrections',
  aliases: [ToolAlias('ImageColorCorrections_image_colorcorrections')],
  titleKey: 'tool.image_colorcorrections',
  descriptionKey: 'image_colorcorrections.description',
  category: 'images',
  opensTools: ['hex_dump', 'hiddendata', 'exif', 'image_fliprotate', 'qr_code'],
  body: FormBody([
    FieldSpec(
      'file',
      'image_colorcorrections.file',
      FileFieldKind(
        extensions: _extensions,
        mimeTypes: _mimeTypes,
        maxBytes: 26214400,
      ),
    ),
    FieldSpec(
      'size',
      'image_colorcorrections.size',
      ChoiceFieldKind([
        Choice('preview', 'image_colorcorrections.size_preview'),
        Choice('original', 'image_colorcorrections.size_original'),
      ]),
      defaultValue: 'preview',
    ),
    FieldSpec(
      'invert',
      'image_colorcorrections.invert',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'grayscale',
      'image_colorcorrections.grayscale',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'brightness',
      'image_colorcorrections.brightness',
      IntegerFieldKind(min: -255, max: 255),
      defaultValue: 0,
    ),
    FieldSpec(
      'exposure',
      'image_colorcorrections.exposure',
      IntegerFieldKind(min: 0, max: 200),
      defaultValue: 100,
    ),
    FieldSpec(
      'saturation',
      'image_colorcorrections.saturation',
      IntegerFieldKind(min: -100, max: 100),
      defaultValue: 0,
    ),
    FieldSpec(
      'contrast',
      'image_colorcorrections.contrast',
      IntegerFieldKind(min: -255, max: 255),
      defaultValue: 0,
    ),
    FieldSpec(
      'gamma',
      'image_colorcorrections.gamma',
      IntegerFieldKind(min: 1, max: 699),
      defaultValue: 100,
    ),
    FieldSpec(
      'hue',
      'image_colorcorrections.hue',
      IntegerFieldKind(min: -180, max: 180),
      defaultValue: 0,
    ),
    FieldSpec(
      'red',
      'image_colorcorrections.red',
      IntegerFieldKind(min: -255, max: 255),
      defaultValue: 0,
    ),
    FieldSpec(
      'green',
      'image_colorcorrections.green',
      IntegerFieldKind(min: -255, max: 255),
      defaultValue: 0,
    ),
    FieldSpec(
      'blue',
      'image_colorcorrections.blue',
      IntegerFieldKind(min: -255, max: 255),
      defaultValue: 0,
    ),
    FieldSpec(
      'edges',
      'image_colorcorrections.edges',
      IntegerFieldKind(min: 0, max: 100),
      defaultValue: 0,
    ),
  ]),
  keywords: ['image_colorcorrections.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Dreamland Fantasy Studios',
      title: 'Image Processing Algorithms',
      sourceUrl: 'https://www.dfstudios.co.uk/articles/programming/image-programming-algorithms/',
    ),
    ToolLicenseOnlineArticle(
      author: 'PocketMagic',
      title: 'Enhance Saturation in Images Programatically',
      sourceUrl: 'https://www.pocketmagic.net/enhance-saturation-in-images-programatically/',
    ),
  ],
);
