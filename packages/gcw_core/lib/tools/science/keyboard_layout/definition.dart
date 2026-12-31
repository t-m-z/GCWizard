/// Text auf eine andere Tastaturbelegung umrechnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const _layouts = [
  Choice('qwerty_us_int', 'keyboard_layout.layout_qwerty_us_int'),
  Choice('qwertz_t1', 'keyboard_layout.layout_qwertz_t1'),
  Choice('fra_azerty', 'keyboard_layout.layout_fra_azerty'),
  Choice('dvorak', 'keyboard_layout.layout_dvorak'),
  Choice('dvorak_i1', 'keyboard_layout.layout_dvorak_i1'),
  Choice('dvorak_i2', 'keyboard_layout.layout_dvorak_i2'),
  Choice('dvorak_i3', 'keyboard_layout.layout_dvorak_i3'),
  Choice('dvorak_ii', 'keyboard_layout.layout_dvorak_ii'),
  Choice('ristome', 'keyboard_layout.layout_ristome'),
  Choice('neo', 'keyboard_layout.layout_neo'),
  Choice('bone', 'keyboard_layout.layout_bone'),
  Choice('colemak', 'keyboard_layout.layout_colemak'),
  Choice('fra_bepo', 'keyboard_layout.layout_fra_bepo'),
];

const keyboardLayoutDefinition = ToolDefinition(
  id: 'keyboard_layout',
  aliases: [ToolAlias('KeyboardLayout_keyboard_layout')],
  titleKey: 'tool.keyboard_layout',
  descriptionKey: 'keyboard_layout.description',
  exampleKey: 'keyboard_layout.example',
  category: 'science',
  groups: ['group.keyboards'],
  body: FormBody([
    FieldSpec('input', 'keyboard_layout.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'from',
      'keyboard_layout.from',
      ChoiceFieldKind(_layouts),
      defaultValue: 'qwertz_t1',
    ),
    FieldSpec(
      'to',
      'keyboard_layout.to',
      ChoiceFieldKind(_layouts),
      defaultValue: 'qwerty_us_int',
    ),
  ]),
  keywords: ['keyboard_layout.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'X.Org Foundation',
      title: 'xkeyboard-config',
      sourceUrl: 'https://www.freedesktop.org/wiki/Software/XKeyboardConfig/',
      customComment: 'Used to check the data',
    ),
  ],
);
