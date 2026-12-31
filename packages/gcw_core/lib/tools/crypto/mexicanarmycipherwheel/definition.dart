/// Chiffrierscheibe der mexikanischen Armee: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const mexicanArmyCipherWheelDefinition = ToolDefinition(
  id: 'mexicanarmycipherwheel',
  aliases: [ToolAlias('MexicanArmyCipherWheel_mexicanarmycipherwheel')],
  titleKey: 'tool.mexicanarmycipherwheel',
  descriptionKey: 'mexicanarmycipherwheel.description',
  exampleKey: 'mexicanarmycipherwheel.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'mexicanarmycipherwheel.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'ring1',
      'mexicanarmycipherwheel.ring1',
      IntegerFieldKind(min: 1, max: 26),
      defaultValue: 1,
    ),
    FieldSpec(
      'ring2',
      'mexicanarmycipherwheel.ring2',
      IntegerFieldKind(min: 27, max: 52),
      defaultValue: 27,
    ),
    FieldSpec(
      'ring3',
      'mexicanarmycipherwheel.ring3',
      IntegerFieldKind(min: 53, max: 78),
      defaultValue: 53,
    ),
    FieldSpec(
      'ring4',
      'mexicanarmycipherwheel.ring4',
      IntegerFieldKind(min: 79, max: 104),
      defaultValue: 79,
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['mexicanarmycipherwheel.keywords'],
);
