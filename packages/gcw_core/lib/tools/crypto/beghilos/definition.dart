/// Beghilos: Metadaten (TOOL-002). Wörter aus Ziffern, die man auf einem
/// Taschenrechner auf dem Kopf liest.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// `g` und `G` haben eigene Ziffern (6 und 9).
const beghilosLowerG = 'lower_g_to_six';

/// Dazu werden 6 und 9 im Text vertauscht.
const beghilosNineToSix = 'nine_to_six';

const beghilosDefinition = ToolDefinition(
  id: 'beghilos',
  aliases: [ToolAlias('Beghilos_beghilos')],
  titleKey: 'tool.beghilos',
  descriptionKey: 'beghilos.description',
  exampleKey: 'beghilos.example',
  category: 'crypto',
  codec: true, // encode: Wort → Ziffern
  body: FormBody([
    FieldSpec('input', 'beghilos.input', TextFieldKind()),
    FieldSpec(
      'type',
      'beghilos.type',
      ChoiceFieldKind([
        Choice(beghilosNineToSix, 'beghilos.type.nine_to_six'),
        Choice(beghilosLowerG, 'beghilos.type.lower_g_to_six'),
      ]),
      defaultValue: beghilosLowerG,
    ),
    FieldSpec(
      'upside_down',
      'beghilos.upside_down',
      FlagFieldKind(),
      defaultValue: true,
    ),
  ]),
  keywords: ['beghilos.keywords'],
  groups: ['group.letter_codes'],
  order: 40,
);
