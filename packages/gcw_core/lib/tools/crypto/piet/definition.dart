/// Piet: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pietDefinition = ToolDefinition(
  id: 'piet',
  aliases: [ToolAlias('Piet_piet')],
  titleKey: 'tool.piet',
  descriptionKey: 'piet.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
  ],
  body: FormBody([
    FieldSpec(
      'text',
      'piet.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'file',
      'piet.file',
      FileFieldKind(
        extensions: ['png', 'gif', 'bmp', 'tif', 'tiff', 'webp', 'jpg', 'jpeg'],
        mimeTypes: [
          'image/png',
          'image/gif',
          'image/bmp',
          'image/tiff',
          'image/webp',
          'image/jpeg',
        ],
        maxBytes: 26214400,
      ),
      mode: 'decode',
    ),
    FieldSpec(
      'codel',
      'piet.codel',
      IntegerFieldKind(min: 0, max: 1000),
      defaultValue: 0,
      mode: 'decode',
    ),
    FieldSpec(
      'program_input',
      'program.program_input',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'steps',
      'program.show_steps',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'decode',
    ),
  ]),
  keywords: ['program.keywords', 'piet.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Piet (Programmiersprache)',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Piet_(Programmiersprache)&oldid=240673094',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'David Morgan-Mar',
      title: 'Piet',
      sourceUrl: 'https://www.dangermouse.net/esoteric/piet.html',
    ),
  ],
);
