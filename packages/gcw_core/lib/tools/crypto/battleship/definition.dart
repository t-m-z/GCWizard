/// Schiffe versenken: Bild aus Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const battleshipDefinition = ToolDefinition(
  id: 'battleship',
  aliases: [ToolAlias('Battleship_battleship')],
  titleKey: 'tool.battleship',
  descriptionKey: 'battleship.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'battleship.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'coordinates',
      'battleship.coordinates',
      ChoiceFieldKind([
        Choice('numbers', 'battleship.coordinates_numbers'),
        Choice('letters', 'battleship.coordinates_letters'),
      ]),
      defaultValue: 'numbers',
    ),
    FieldSpec(
      'source',
      'battleship.source',
      ChoiceFieldKind([
        Choice('text', 'battleship.source_text'),
        Choice('drawing', 'battleship.source_drawing'),
      ]),
      defaultValue: 'text',
      mode: 'encode',
    ),
  ]),
  keywords: ['battleship.keywords'],
);
