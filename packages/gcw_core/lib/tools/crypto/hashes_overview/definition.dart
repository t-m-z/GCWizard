/// Alle Hashes eines Textes: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hashesOverviewDefinition = ToolDefinition(
  id: 'hashes_overview',
  aliases: [ToolAlias('HashOverview_hashes_overview')],
  titleKey: 'tool.hashes_overview',
  descriptionKey: 'hashes_overview.description',
  category: 'crypto',
  groups: ['group.hashes'],
  body: FormBody([
    FieldSpec('input', 'hashes_overview.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'hashes_overview.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['hashes_overview.keywords'],
);
