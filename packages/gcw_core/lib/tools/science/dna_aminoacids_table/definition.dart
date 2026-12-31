/// Liste der Aminosäuren: Metadaten.
library;

import '../../../src/tool.dart';

const dnaAminoacidsTableDefinition = ToolDefinition(
  id: 'dna_aminoacids_table',
  aliases: [ToolAlias('DNAAminoAcidsTable_dna_aminoacids_table')],
  titleKey: 'tool.dna_aminoacids_table',
  descriptionKey: 'dna_aminoacids_table.description',
  category: 'science',
  groups: ['group.dna'],
  body: FormBody([]),
  keywords: ['dna_aminoacids_table.keywords'],
);
