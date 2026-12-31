/// Nonogramm: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const nonogramDefinition = ToolDefinition(
  id: 'nonogramsolver',
  aliases: [ToolAlias('NonogramSolver_nonogramsolver')],
  titleKey: 'tool.nonogramsolver',
  descriptionKey: 'nonogramsolver.description',
  category: 'games',
  codec: true,
  codecLabels: CodecLabels.solve,
  body: FormBody([
    FieldSpec(
      'rows',
      'nonogramsolver.rows',
      TextFieldKind(multiline: true),
      mode: 'decode',
    ),
    FieldSpec(
      'columns',
      'nonogramsolver.columns',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'number',
      'board.number',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 1,
      mode: 'decode',
    ),
    FieldSpec(
      'file',
      'nonogramsolver.image',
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
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'board',
      'nonogramsolver.board',
      BoardFieldKind(),
      mode: 'encode',
    ),
    FieldSpec(
      'width',
      'nonogramsolver.width',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 10,
      mode: 'encode',
    ),
    FieldSpec(
      'height',
      'nonogramsolver.height',
      IntegerFieldKind(min: 1, max: 100),
      defaultValue: 10,
      mode: 'encode',
    ),
  ]),
  keywords: ['nonogramsolver.keywords'],
);
