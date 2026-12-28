/// Multitool: Metadaten. Eingabe + Mehrfachauswahl der Decoder.
///
/// Die Optionen sind reine Daten aus `members_data.dart`; die Funktionen
/// liegen in `members.dart` und werden erst mit dem Tool-Modul geladen (T4).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const multiToolDefinition = ToolDefinition(
  id: 'multi_tool',
  titleKey: 'tool.multi_tool',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'multi_tool.input', TextFieldKind(multiline: true)),
    // Sichtbarer Startwert: alle Decoder gewählt. Eine leere Auswahl ist
    // erlaubt und liefert ein leeres Ergebnis – nichts wird still ergänzt.
    FieldSpec(
      'decoders',
      'multi_tool.decoders',
      MultiFieldKind(multiToolMembers),
      defaultValue: ['rot13', 'atbash'],
    ),
  ]),
  keywords: ['multi_tool.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.letter_codes'],
  order: 90,
);
