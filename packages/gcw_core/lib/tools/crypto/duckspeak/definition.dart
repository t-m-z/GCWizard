/// Entensprache: jedes halbe Byte ein Nak-Laut: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const duckSpeakDefinition = ToolDefinition(
  id: 'duckspeak',
  aliases: [ToolAlias('DuckSpeak_duckspeak')],
  titleKey: 'tool.duckspeak',
  descriptionKey: 'duckspeak.description',
  exampleKey: 'duckspeak.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'duckspeak.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'version',
      'duckspeak.version',
      ChoiceFieldKind([
        Choice('text', 'duckspeak.version_text'),
        Choice('digits', 'duckspeak.version_digits'),
      ]),
      defaultValue: 'text',
    ),
  ]),
  groups: ['group.language_games'],
  keywords: ['duckspeak.keywords'],
);
