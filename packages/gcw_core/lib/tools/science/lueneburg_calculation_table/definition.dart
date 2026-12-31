/// Lüneburger Rechentisch: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const lueneburgCalculationTableDefinition = ToolDefinition(
  id: 'lueneburg_calculation_table',
  aliases: [
    ToolAlias('LuenebuergCalculationTable_lueneburg_calculation_table'),
  ],
  titleKey: 'tool.lueneburg_calculation_table',
  descriptionKey: 'lueneburg_calculation_table.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'calculation',
      'lueneburg_calculation_table.calculation',
      DisplayFieldKind(),
    ),
  ]),
  keywords: ['lueneburg_calculation_table.keywords'],
  licenses: [
    ToolLicenseOfflineArticle(
      author: 'Museum Lüneburg',
      title: 'Münzrechentisch aus dem Lüneburger Rathaus',
    ),
  ],
);
