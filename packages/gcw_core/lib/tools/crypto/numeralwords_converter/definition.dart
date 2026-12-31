/// Zahlen und Zahlwörter umrechnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const numeralWordsConverterDefinition = ToolDefinition(
  id: 'numeralwords_converter',
  aliases: [ToolAlias('NumeralWordsConverter_numeralwords_converter')],
  titleKey: 'tool.numeralwords_converter',
  descriptionKey: 'numeralwords_converter.description',
  exampleKey: 'numeralwords_converter.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.words,
  body: FormBody([
    FieldSpec(
      'number',
      'numeral_words.number',
      IntegerFieldKind(min: -999999999999999, max: 999999999999999),
      defaultValue: 1,
      mode: 'encode',
    ),
    FieldSpec('word', 'numeral_words.word', TextFieldKind(), mode: 'decode'),
    FieldSpec(
      'language',
      'numeral_words.language',
      ChoiceFieldKind([
        Choice('klingon', 'numeral_words.klingon'),
        Choice('maori', 'numeral_words.maori'),
        Choice('minion', 'numeral_words.minion'),
        Choice('navi', 'numeral_words.navi'),
        Choice('romanian', 'numeral_words.romanian'),
        Choice('shadok', 'numeral_words.shadok'),
      ]),
      defaultValue: 'klingon',
    ),
  ]),
  keywords: ['numeralwords_converter.keywords'],
);
