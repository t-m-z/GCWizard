/// UPC-A: Ziffern als Balkenbreiten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const universalProductCodeDefinition = ToolDefinition(
  id: 'universalproductcode',
  aliases: [ToolAlias('UniversalProductCode_universalproductcode')],
  titleKey: 'tool.universalproductcode',
  category: 'crypto',
  opensTools: ['binary2image'],
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'universalproductcode.input',
      TextFieldKind(multiline: true),
    ),
  ]),
  keywords: ['universalproductcode.keywords'],
);
