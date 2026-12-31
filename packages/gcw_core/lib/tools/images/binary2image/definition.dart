/// Binärcode zu Bild: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const binary2imageDefinition = ToolDefinition(
  id: 'binary2image',
  aliases: [ToolAlias('Binary2Image_binary2image')],
  titleKey: 'tool.binary2image',
  descriptionKey: 'binary2image.description',
  exampleKey: 'binary2image.example',
  category: 'images',
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
  ],
  body: FormBody([
    FieldSpec('input', 'binary2image.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'layout',
      'binary2image.layout',
      ChoiceFieldKind([
        Choice('lines', 'binary2image.layout_lines'),
        Choice('square', 'binary2image.layout_square'),
        Choice('rows', 'binary2image.layout_rows'),
        Choice('columns', 'binary2image.layout_columns'),
      ]),
      defaultValue: 'lines',
    ),
    FieldSpec(
      'count',
      'binary2image.count',
      IntegerFieldKind(min: 1, max: 10000),
      defaultValue: 10,
      when: ShowWhen('layout', {'rows', 'columns'}),
    ),
    FieldSpec(
      'invert',
      'binary2image.invert',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['binary2image.keywords'],
);
