/// Animierte Bilder: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const animatedImageDefinition = ToolDefinition(
  id: 'animated_image',
  aliases: [ToolAlias('AnimatedImage_animated_image')],
  titleKey: 'tool.animated_image',
  descriptionKey: 'animated_image.description',
  category: 'images',
  codec: true,
  codecLabels: CodecLabels.split,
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
      'animation.file',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
      ),
    ),
    FieldSpec(
      'file2',
      'animation.file2',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'file3',
      'animation.file3',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'file4',
      'animation.file4',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'sequence',
      'animation.sequence',
      TextFieldKind(),
      defaultValue: '',
      mode: 'encode',
    ),
    FieldSpec(
      'duration',
      'animated_image.duration',
      IntegerFieldKind(min: 10, max: 600000),
      defaultValue: 500,
      mode: 'encode',
    ),
    FieldSpec(
      'back',
      'animated_image.back',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'encode',
    ),
    FieldSpec(
      'total',
      'animated_image.total',
      IntegerFieldKind(min: 0, max: 86400000),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec(
      'loops',
      'animation.loops',
      IntegerFieldKind(min: 0, max: 65536),
      defaultValue: 0,
      mode: 'encode',
    ),
    FieldSpec(
      'scale',
      'animation.scale',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 100,
      mode: 'encode',
    ),
  ]),
  keywords: ['animation.keywords', 'animated_image.keywords'],
);
