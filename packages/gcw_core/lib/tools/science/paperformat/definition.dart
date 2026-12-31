/// Papierformate: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const paperFormatDefinition = ToolDefinition(
  id: 'paperformat',
  aliases: [ToolAlias('PaperFormats_paperformat')],
  titleKey: 'tool.paperformat',
  descriptionKey: 'paperformat.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'series',
      'paperformat.series',
      ChoiceFieldKind([
        Choice('a', 'paperformat.series_a'),
        Choice('b', 'paperformat.series_b'),
        Choice('c', 'paperformat.series_c'),
        Choice('d', 'paperformat.series_d'),
        Choice('us', 'paperformat.series_us'),
        Choice('ansi', 'paperformat.series_ansi'),
        Choice('arch', 'paperformat.series_arch'),
      ]),
      defaultValue: 'a',
    ),
    FieldSpec(
      'unit',
      'paperformat.unit',
      ChoiceFieldKind([
        Choice('millimeter', 'paperformat.unit_millimeter'),
        Choice('meter', 'paperformat.unit_meter'),
        Choice('inch', 'paperformat.unit_inch'),
      ]),
      defaultValue: 'millimeter',
    ),
  ]),
  keywords: ['paperformat.keywords'],
);
