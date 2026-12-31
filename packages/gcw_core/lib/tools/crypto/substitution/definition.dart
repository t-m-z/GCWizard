/// Ersetzen: Buchstaben und Gruppen durch andere: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const substitutionDefinition = ToolDefinition(
  id: 'substitution',
  aliases: [ToolAlias('Substitution_substitution')],
  titleKey: 'tool.substitution',
  descriptionKey: 'substitution.description',
  exampleKey: 'substitution.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'substitution.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'rules',
      'substitution.rules',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'case_sensitive',
      'substitution.case_sensitive',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['substitution.keywords'],
);
