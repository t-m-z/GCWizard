/// Farben nach RAL Classic: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ralcolorcodesDefinition = ToolDefinition(
  id: 'ralcolorcodes',
  aliases: [ToolAlias('RALColorCodes_ralcolorcodes')],
  titleKey: 'tool.ralcolorcodes',
  descriptionKey: 'ralcolorcodes.description',
  category: 'science',
  groups: ['group.colors'],
  opensTools: ['colors'],
  body: FormBody([FieldSpec('search', 'colors.search', TextFieldKind())]),
  keywords: ['ralcolorcodes.keywords'],
);
