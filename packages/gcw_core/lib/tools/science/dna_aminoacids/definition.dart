/// Text als Aminosäure-Kürzel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const dnaAminoacidsDefinition = ToolDefinition(
  id: 'dna_aminoacids',
  aliases: [ToolAlias('DNAAminoAcids_dna_aminoacids')],
  titleKey: 'tool.dna_aminoacids',
  descriptionKey: 'dna_aminoacids.description',
  exampleKey: 'dna_aminoacids.example',
  category: 'science',
  codec: true,
  groups: ['group.dna'],
  body: FormBody([
    FieldSpec('input', 'dna_aminoacids.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['dna_aminoacids.keywords'],
);
