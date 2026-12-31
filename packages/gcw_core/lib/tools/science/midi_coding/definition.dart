/// Text als Noten nach MIDI: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const midiCodingDefinition = ToolDefinition(
  id: 'midi_coding',
  aliases: [ToolAlias('MIDICoding_midi_coding')],
  titleKey: 'tool.midi_coding',
  descriptionKey: 'midi_coding.description',
  exampleKey: 'midi_coding.example',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'midi_coding.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'naming',
      'midi_coding.naming',
      ChoiceFieldKind([
        Choice('frequency', 'midi_coding.frequency'),
        Choice('helmholtz', 'midi_coding.helmholtz'),
        Choice('scientific', 'midi_coding.scientific'),
        Choice('german', 'midi_coding.german'),
        Choice('italian', 'midi_coding.italian'),
      ]),
      defaultValue: 'scientific',
    ),
  ]),
  keywords: ['midi_coding.keywords'],
);
