/// JAB Code: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const jabCodeDefinition = ToolDefinition(
  id: 'jab_code',
  aliases: [ToolAlias('JabCode_jab_code')],
  titleKey: 'tool.jab_code',
  descriptionKey: 'jab_code.description',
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
      'jab_code.input',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'colors',
      'jab_code.colors',
      ChoiceFieldKind([
        Choice('4', 'jab_code.colors_4'),
        Choice('8', 'jab_code.colors_8'),
      ]),
      defaultValue: '8',
      mode: 'encode',
    ),
    FieldSpec(
      'level',
      'jab_code.level',
      IntegerFieldKind(min: 1, max: 10),
      defaultValue: 3,
      mode: 'encode',
    ),
    FieldSpec(
      'module_size',
      'jab_code.module_size',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 12,
      mode: 'encode',
    ),
    FieldSpec(
      'file',
      'jab_code.file',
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
  keywords: ['jab_code.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Fraunhofer SIT',
      title: 'jabcode',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20260916222148/https://github.com/jabcode/jabcode/blob/master/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20260916222137/https://github.com/jabcode/jabcode',
    ),
  ],
);
