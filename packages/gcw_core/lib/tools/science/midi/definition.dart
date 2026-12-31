/// Noten, Instrumente und Schlagzeug nach MIDI: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const midiDefinition = ToolDefinition(
  id: 'midi',
  aliases: [ToolAlias('MIDI_midi')],
  titleKey: 'tool.midi',
  descriptionKey: 'midi.description',
  exampleKey: 'midi.example',
  category: 'science',
  opensTools: ['waveform', 'hex_dump'],
  body: FormBody([
    FieldSpec(
      'show',
      'midi.show',
      ChoiceFieldKind([
        Choice('notes', 'midi.show_notes'),
        Choice('instruments', 'midi.show_instruments'),
        Choice('percussion', 'midi.show_percussion'),
      ]),
      defaultValue: 'notes',
    ),
    FieldSpec('search', 'midi.search', TextFieldKind(), defaultValue: '*'),
  ]),
  keywords: ['midi.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Frequenzen der gleichstufigen Stimmung',
      sourceUrl: 'https://de.wikipedia.org/wiki/Frequenzen_der_gleichstufigen_Stimmung',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'General MIDI',
      sourceUrl: 'https://en.wikipedia.org/wiki/General_MIDI',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
