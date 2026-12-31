/// Ziffern mit Steuertasten zeichnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wasdDefinition = ToolDefinition(
  id: 'wasd',
  aliases: [ToolAlias('WASD_wasd')],
  titleKey: 'tool.wasd',
  descriptionKey: 'wasd.description',
  exampleKey: 'wasd.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'wasd.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'keys',
      'wasd.keys',
      ChoiceFieldKind([
        Choice('cursors', 'wasd.keys_cursors'),
        Choice('nwse', 'wasd.keys_nwse'),
        Choice('nwso', 'wasd.keys_nwso'),
        Choice('arrows', 'wasd.keys_arrows'),
        Choice('wasd', 'wasd.keys_wasd'),
        Choice('uldr', 'wasd.keys_uldr'),
        Choice('olur', 'wasd.keys_olur'),
        Choice('esdf', 'wasd.keys_esdf'),
        Choice('wqse', 'wasd.keys_wqse'),
        Choice('ijmk', 'wasd.keys_ijmk'),
        Choice('vlzr', 'wasd.keys_vlzr'),
        Choice('numeric', 'wasd.keys_numeric'),
        Choice('custom', 'wasd.keys_custom'),
      ]),
      defaultValue: 'cursors',
    ),
    FieldSpec(
      'own_keys',
      'wasd.own_keys',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('keys', {'custom'}),
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['wasd.keywords'],
);
