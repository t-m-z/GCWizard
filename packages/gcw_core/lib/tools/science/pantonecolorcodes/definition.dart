/// Farben nach Pantone: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pantonecolorcodesDefinition = ToolDefinition(
  id: 'pantonecolorcodes',
  aliases: [ToolAlias('PantoneColorCodes_pantonecolorcodes')],
  titleKey: 'tool.pantonecolorcodes',
  descriptionKey: 'pantonecolorcodes.description',
  category: 'science',
  groups: ['group.colors'],
  opensTools: ['colors'],
  body: FormBody([FieldSpec('search', 'colors.search', TextFieldKind())]),
  keywords: ['pantonecolorcodes.keywords'],
);
