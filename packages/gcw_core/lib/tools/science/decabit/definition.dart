/// Decabit: Impulse der Rundsteuertechnik: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const decabitDefinition = ToolDefinition(
  id: 'decabit',
  aliases: [ToolAlias('Decabit_decabit')],
  titleKey: 'tool.decabit',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'decabit.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'numeric',
      'decabit.numeric',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec('plus', 'decabit.plus', TextFieldKind(), defaultValue: '+'),
    FieldSpec('minus', 'decabit.minus', TextFieldKind(), defaultValue: '-'),
  ]),
  keywords: ['decabit.keywords'],
);
