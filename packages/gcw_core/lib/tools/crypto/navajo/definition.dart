/// Navajo-Code: Text mit dem Wörterbuch der Codesprecher: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const navajoDefinition = ToolDefinition(
  id: 'navajo',
  aliases: [ToolAlias('Navajo_navajo')],
  titleKey: 'tool.navajo',
  descriptionKey: 'navajo.description',
  exampleKey: 'navajo.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'navajo.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'source',
      'navajo.source',
      ChoiceFieldKind([
        Choice('alphabet', 'navajo.source_alphabet'),
        Choice('dictionary', 'navajo.source_dictionary'),
      ]),
      defaultValue: 'alphabet',
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['navajo.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Naval History and Heritage Command',
      title: "Navajo Code Talkers' Dictionary",
      sourceUrl: 'https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/n/navajo-code-talker-dictionary.html',
    ),
  ],
);
