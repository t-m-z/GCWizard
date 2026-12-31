/// Zahlensysteme: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const numeralBasesDefinition = ToolDefinition(
  id: 'numeralbases',
  aliases: [ToolAlias('NumeralBases_numeralbases')],
  titleKey: 'tool.numeralbases',
  descriptionKey: 'numeralbases.description',
  exampleKey: 'numeralbases.example',
  category: 'numbers',
  body: FormBody([
    FieldSpec('input', 'numeralbases.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'from',
      'numeralbases.from',
      IntegerFieldKind(min: -62, max: 62),
      defaultValue: 16,
    ),
    FieldSpec(
      'output',
      'numeralbases.output',
      ChoiceFieldKind([
        Choice('frequent', 'numeralbases.output_frequent'),
        Choice('single', 'numeralbases.output_single'),
      ]),
      defaultValue: 'frequent',
    ),
    FieldSpec(
      'to',
      'numeralbases.to',
      IntegerFieldKind(min: -62, max: 62),
      defaultValue: 10,
      when: ShowWhen('output', {'single'}),
    ),
  ]),
  keywords: ['numeralbases.keywords'],
);
