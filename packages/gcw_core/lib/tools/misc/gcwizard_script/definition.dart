/// GCWizard Script: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gcwizardScriptDefinition = ToolDefinition(
  id: 'gcwizard_script',
  aliases: [ToolAlias('GCWizardScript_gcwizard_script')],
  titleKey: 'tool.gcwizard_script',
  descriptionKey: 'gcwizard_script.description',
  category: 'misc',
  opensTools: [
    'coords_openmap',
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
    'waveform',
  ],
  runMode: RunMode.manual,
  body: CustomBody(CustomKind.full, [
    FieldSpec(
      'script',
      'gcwizard_script.script',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'input',
      'gcwizard_script.input',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'file',
      'gcwizard_script.file',
      FileFieldKind(optional: true, maxBytes: 1000000),
    ),
    FieldSpec(
      'location',
      'gcwizard_script.location',
      CoordinateFieldKind(optional: true),
    ),
    FieldSpec(
      'date',
      'gcwizard_script.date',
      DateTimeFieldKind(),
      defaultValue: '2026-01-01T12:00:00',
    ),
    // Anders als sonst mit Startwert: Die meisten Skripte würfeln nicht. Wenn
    // doch, trägt die View eine neue Startzahl ein.
    FieldSpec('seed', 'seed.label', SeedFieldKind(), defaultValue: 1),
  ]),
  keywords: ['gcwizard_script.keywords'],
  licenses: [
    ToolLicenseOnlineBook(
      author: 'Herbert Schildt',
      title: 'The art of C: elegant programming solutions',
      sourceUrl:
          'https://archive.org/details/artofcelegantpro0000schi/mode/2up',
      year: 1991,
      isbn: '978-0078816918',
      publisher: 'McGrawHill',
      customComment: 'Page 296ff; no objection letter dated 2023-01-18',
    ),
  ],
);
