/// Text mischen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerTextDefinition = ToolDefinition(
  id: 'randomizer_text',
  aliases: [ToolAlias('RandomizerText_randomizer_text')],
  titleKey: 'tool.randomizer_text',
  descriptionKey: 'randomizer_text.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec('text', 'randomizer_text.text', TextFieldKind(multiline: true)),
    FieldSpec(
      'scope',
      'randomizer_text.scope',
      ChoiceFieldKind([
        Choice('characters', 'randomizer_text.characters'),
        Choice('lines', 'randomizer_text.lines'),
      ]),
      defaultValue: 'characters',
    ),
    FieldSpec(
      'remove_spaces',
      'randomizer_text.remove_spaces',
      FlagFieldKind(),
      defaultValue: true,
      when: ShowWhen('scope', {'characters'}),
    ),
    seedField,
  ]),
  keywords: ['randomizer.keywords', 'randomizer_text.keywords'],
);
