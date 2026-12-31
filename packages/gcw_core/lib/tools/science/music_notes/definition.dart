/// Noten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const musicNotesDefinition = ToolDefinition(
  id: 'music_notes',
  aliases: [ToolAlias('MusicNotes_music_notes')],
  titleKey: 'tool.music_notes',
  descriptionKey: 'music_notes.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'clef',
      'music_notes.clef',
      ChoiceFieldKind([
        Choice('treble', 'music_notes.treble'),
        Choice('alto', 'music_notes.alto'),
        Choice('bass', 'music_notes.bass'),
      ]),
      defaultValue: 'treble',
    ),
    FieldSpec(
      'naming',
      'music_notes.naming',
      ChoiceFieldKind([
        Choice('german', 'music_notes.b_german'),
        Choice('english', 'music_notes.b_english'),
      ]),
      defaultValue: 'german',
      mode: 'encode',
    ),
    FieldSpec(
      'input',
      'music_notes.names',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec('segments', 'display.signs', DisplayFieldKind(), mode: 'decode'),
  ]),
  keywords: ['music_notes.keywords'],
);
