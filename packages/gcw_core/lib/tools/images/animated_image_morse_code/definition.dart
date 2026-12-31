/// Morsecode in animierten Bildern: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const animatedImageMorseCodeDefinition = ToolDefinition(
  id: 'animated_image_morse_code',
  aliases: [ToolAlias('AnimatedImageMorseCode_animated_image_morse_code')],
  titleKey: 'tool.animated_image_morse_code',
  descriptionKey: 'animated_image_morse_code.description',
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
      'file',
      'animated_image_morse_code.file',
      FileFieldKind(extensions: ['gif', 'png', 'webp'], maxBytes: 26214400),
      mode: 'decode',
    ),
    FieldSpec(
      'signals',
      'animated_image_morse_code.signals',
      TextFieldKind(),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'text',
      'animated_image_morse_code.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'on',
      'animated_image_morse_code.on',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'off',
      'animated_image_morse_code.off',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'more',
      'animated_image_morse_code.more',
      FileFieldKind(
        extensions: ['gif', 'png', 'webp', 'jpg', 'jpeg', 'bmp', 'zip'],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'dot',
      'animated_image_morse_code.dot',
      IntegerFieldKind(min: 20, max: 60000),
      defaultValue: 400,
      mode: 'encode',
    ),
    FieldSpec(
      'start',
      'animated_image_morse_code.start',
      TextFieldKind(),
      defaultValue: '',
      mode: 'encode',
    ),
    FieldSpec(
      'end',
      'animated_image_morse_code.end',
      TextFieldKind(),
      defaultValue: '',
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
  keywords: ['animation.keywords', 'animated_image_morse_code.keywords'],
);
