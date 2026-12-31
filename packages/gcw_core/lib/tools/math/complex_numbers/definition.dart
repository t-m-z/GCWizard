/// Komplexe Zahlen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const complexNumbersDefinition = ToolDefinition(
  id: 'complex_numbers',
  aliases: [ToolAlias('ComplexNumbers_complex_numbers')],
  titleKey: 'tool.complex_numbers',
  descriptionKey: 'complex_numbers.description',
  exampleKey: 'complex_numbers.example',
  category: 'math',
  body: FormBody([
    FieldSpec(
      'direction',
      'complex_numbers.direction',
      ChoiceFieldKind([
        Choice('polar', 'complex_numbers.direction_polar'),
        Choice('cartesian', 'complex_numbers.direction_cartesian'),
      ]),
      defaultValue: 'polar',
    ),
    FieldSpec(
      'real',
      'complex_numbers.real',
      DecimalFieldKind(),
      defaultValue: 3.0,
      when: ShowWhen('direction', {'polar'}),
    ),
    FieldSpec(
      'imaginary',
      'complex_numbers.imaginary',
      DecimalFieldKind(),
      defaultValue: 4.0,
      when: ShowWhen('direction', {'polar'}),
    ),
    FieldSpec(
      'radius',
      'complex_numbers.radius',
      DecimalFieldKind(),
      defaultValue: 5.0,
      when: ShowWhen('direction', {'cartesian'}),
    ),
    FieldSpec(
      'angle',
      'complex_numbers.angle',
      DecimalFieldKind(),
      defaultValue: 60.0,
      when: ShowWhen('direction', {'cartesian'}),
    ),
  ]),
  keywords: ['complex_numbers.keywords'],
);
