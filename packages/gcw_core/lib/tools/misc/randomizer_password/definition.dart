/// Passwörter erzeugen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const randomizerPasswordDefinition = ToolDefinition(
  id: 'randomizer_password',
  aliases: [ToolAlias('RandomizerPassword_randomizer_password')],
  titleKey: 'tool.randomizer_password',
  descriptionKey: 'randomizer_password.description',
  category: 'misc',
  groups: ['group.randomizer'],
  body: FormBody([
    FieldSpec(
      'count',
      'randomizer.count',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 1,
    ),
    FieldSpec(
      'length',
      'randomizer_password.length',
      IntegerFieldKind(min: 1, max: 1000),
      defaultValue: 16,
    ),
    FieldSpec(
      'capitals',
      'randomizer_password.capitals',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'small',
      'randomizer_password.small',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'digits',
      'randomizer_password.digits',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'space',
      'randomizer_password.space',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'special',
      'randomizer_password.special',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'special_characters',
      'randomizer_password.special_characters',
      TextFieldKind(),
      defaultValue: r'''°!"§$%&/()=?,.;:_-+#'*^{[]}\<>|''',
      when: ShowWhen('special', {true}),
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(long: true)),
  ]),
  keywords: ['randomizer.keywords', 'randomizer_password.keywords'],
);
