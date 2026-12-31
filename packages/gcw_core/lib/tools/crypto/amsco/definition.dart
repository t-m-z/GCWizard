/// AMSCO-Chiffre: Metadaten (TOOL-002). Spaltentausch mit abwechselnd einem und
/// zwei Zeichen je Feld.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Das erste Feld enthält ein Zeichen.
const amscoOne = 'one';

/// Das erste Feld enthält zwei Zeichen.
const amscoTwo = 'two';

const amscoDefinition = ToolDefinition(
  id: 'amsco',
  aliases: [ToolAlias('Amsco_amsco')],
  titleKey: 'tool.amsco',
  descriptionKey: 'amsco.description',
  exampleKey: 'amsco.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'amsco.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'first_entry',
      'amsco.first_entry',
      ChoiceFieldKind([
        Choice(amscoOne, 'amsco.first_entry.one'),
        Choice(amscoTwo, 'amsco.first_entry.two'),
      ]),
      defaultValue: amscoOne,
    ),
    FieldSpec('key', 'amsco.key', TextFieldKind()),
  ]),
  keywords: ['amsco.keywords'],
);
