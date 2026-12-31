/// ROT-13: Metadaten (TOOL-002). Nur Daten – diese Datei wird beim App-Start
/// für Liste und Suche geladen, die Logik erst beim Öffnen.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rot13Definition = ToolDefinition(
  id: 'rotation_rot13', // stabil: Links, Verlauf, Tabs, REST
  aliases: [ToolAlias('rot13'), ToolAlias('Rot13_rotation_rot13')],
  titleKey: 'tool.rotation_rot13', // statischer Schlüssel (L10N-002)
  descriptionKey: 'rotation_rot13.description',
  exampleKey: 'rotation_rot13.example',
  category: 'crypto',
  // `codec: true` = zwei Richtungen. Daraus entstehen automatisch der
  // Umschalter in der UI, der Schlüssel `mode` und das OpenAPI-Enum (T5).
  codec: true,
  body: FormBody([
    FieldSpec('input', 'rotation_rot13.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['rotation_rot13.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.letter_codes'],
  order: 10,
);
