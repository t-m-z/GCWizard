/// Flughäfen nach Code oder Namen suchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const iataicaoDefinition = ToolDefinition(
  id: 'iataicao',
  aliases: [ToolAlias('IATAICAOSearch_iataicao')],
  titleKey: 'tool.iataicao',
  descriptionKey: 'iataicao.description',
  exampleKey: 'iataicao.example',
  category: 'science',
  body: FormBody([
    FieldSpec('search', 'iataicao.search', TextFieldKind()),
    FieldSpec(
      'by',
      'iataicao.by',
      ChoiceFieldKind([
        Choice('all', 'iataicao.by_all'),
        Choice('code', 'iataicao.by_code'),
        Choice('name', 'iataicao.by_name'),
      ]),
      defaultValue: 'all',
    ),
  ]),
  keywords: ['iataicao.keywords'],
);
