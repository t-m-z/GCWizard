/// Preußischer optischer Telegraf (1832): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const prussiaTelegraphDefinition = ToolDefinition(
  id: 'telegraph_prussia',
  aliases: [ToolAlias('PrussiaTelegraph_telegraph_prussia')],
  titleKey: 'tool.telegraph_prussia',
  descriptionKey: 'telegraph_prussia.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'segments',
      'telegraph.signs',
      DisplayFieldKind(),
      mode: 'decode',
    ),
  ]),
  keywords: ['telegraph_prussia.keywords'],
  licenses: [
    ToolLicenseOfflineBook(
      author: 'Königl. Preuss. Telegraphendirection',
      title: 'Classe 5.2 Wörterbuch für die Telegraphisten-Correspondenz. Instruction. Erster Abschnitt. Die Behandlung des Apparates. Instruction. Zweiter Abschnitt. Das Telegraphieren.',
      privatePermission: ToolLicensePrivatePermission(
        author: 'Sandy Lang, Bibliothek, Museum für Kommunikation Frankfurt',
        medium: 'e-Mail',
        year: 2021,
        month: 11,
        day: 26,
      ),
    ),
  ],
);
