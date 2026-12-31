/// Eingeschlossene Flächen: Löcher in Buchstaben und Ziffern zählen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const enclosedAreasDefinition = ToolDefinition(
  id: 'enclosedareas',
  aliases: [ToolAlias('EnclosedAreas_enclosedareas')],
  titleKey: 'tool.enclosedareas',
  descriptionKey: 'enclosedareas.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'enclosedareas.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'closed_four',
      'enclosedareas.closed_four',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'only_digits',
      'enclosedareas.only_digits',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['enclosedareas.keywords'],
);
