/// Text als DNA oder mRNA: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const dnaNucleicacidsequenceDefinition = ToolDefinition(
  id: 'dna_nucleicacidsequence',
  aliases: [ToolAlias('DNANucleicAcidSequence_dna_nucleicacidsequence')],
  titleKey: 'tool.dna_nucleicacidsequence',
  category: 'science',
  codec: true,
  groups: ['group.dna'],
  body: FormBody([
    FieldSpec(
      'input',
      'dna_nucleicacidsequence.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'type',
      'dna_nucleicacidsequence.type',
      ChoiceFieldKind([
        Choice('dna', 'dna_nucleicacidsequence.type_dna'),
        Choice('mrna', 'dna_nucleicacidsequence.type_mrna'),
      ]),
      defaultValue: 'dna',
      mode: 'encode',
    ),
  ]),
  keywords: ['dna_nucleicacidsequence.keywords'],
);
