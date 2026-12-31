/// Listen mischen und auslosen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerListsDefinition = ToolDefinition(
  id: 'randomizer_lists',
  aliases: [ToolAlias('RandomizerLists_randomizer_lists')],
  titleKey: 'tool.randomizer_lists',
  descriptionKey: 'randomizer_lists.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'items',
      'randomizer_lists.items',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'action',
      'randomizer_lists.action',
      ChoiceFieldKind([
        Choice('shuffle', 'randomizer_lists.shuffle'),
        Choice('draw', 'randomizer_lists.draw'),
        Choice('groups', 'randomizer_lists.groups'),
        Choice('group_size', 'randomizer_lists.group_size'),
      ]),
      defaultValue: 'shuffle',
    ),
    FieldSpec(
      'number',
      'randomizer_lists.number',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 2,
      when: ShowWhen('action', {'draw', 'groups', 'group_size'}),
    ),
    FieldSpec(
      'limit',
      'randomizer_lists.limit',
      IntegerFieldKind(min: 0, max: 1000),
      defaultValue: 0,
      when: ShowWhen('action', {'groups', 'group_size'}),
    ),
    seedField,
  ]),
  savedInputs: SavedInputs(['items']),
  keywords: ['randomizer.keywords', 'randomizer_lists.keywords'],
);
