/// Farbräume umrechnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const colorsDefinition = ToolDefinition(
  id: 'colors',
  aliases: [ToolAlias('ColorTool_colors')],
  titleKey: 'tool.colors',
  descriptionKey: 'colors.description',
  category: 'science',
  groups: ['group.colors'],
  opensTools: ['ralcolorcodes', 'pantonecolorcodes', 'xkcdcolorcodes'],
  body: CustomBody(CustomKind.input, [
    FieldSpec(
      'space',
      'colors.space',
      ChoiceFieldKind([
        Choice('rgb', 'colors.space_rgb'),
        Choice('hex', 'colors.space_hex'),
        Choice('hsv', 'colors.space_hsv'),
        Choice('hsl', 'colors.space_hsl'),
        Choice('hsi', 'colors.space_hsi'),
        Choice('cmyk', 'colors.space_cmyk'),
        Choice('cmy', 'colors.space_cmy'),
        Choice('yuv', 'colors.space_yuv'),
        Choice('ypbpr', 'colors.space_ypbpr'),
        Choice('ycbcr', 'colors.space_ycbcr'),
        Choice('yiq', 'colors.space_yiq'),
      ]),
      defaultValue: 'rgb',
    ),
    FieldSpec(
      'value',
      'colors.value',
      TextFieldKind(),
      defaultValue: '255, 155, 0',
    ),
  ]),
  keywords: ['colors.keywords'],
);
