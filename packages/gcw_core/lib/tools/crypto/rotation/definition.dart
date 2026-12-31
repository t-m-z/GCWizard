/// ROT-5, ROT-18 und ROT-47: Metadaten einer Familie (TOOL-013). Beide Richtungen
/// sind gleich, darum kein Codec. ROT-13 ist ein eigenes Tool.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rotationDefinition = ToolDefinition(
  id: 'rotation',
  aliases: [
    ToolAlias('rot5', {'member': 'rot5'}),
    ToolAlias('Rot5_rotation_rot5', {'member': 'rot5'}),
    ToolAlias('rot18', {'member': 'rot18'}),
    ToolAlias('Rot18_rotation_rot18', {'member': 'rot18'}),
    ToolAlias('rot47', {'member': 'rot47'}),
    ToolAlias('Rot47_rotation_rot47', {'member': 'rot47'}),
  ],
  titleKey: 'tool.rotation',
  descriptionKey: 'rotation.description',
  category: 'crypto',
  body: FamilyBody(
    [
      Choice(
        'rot5',
        'member.rotation_rot5',
        keywords: ['rotation.rot5.keywords'],
      ),
      Choice(
        'rot18',
        'member.rotation_rot18',
        keywords: ['rotation.rot18.keywords'],
      ),
      Choice(
        'rot47',
        'member.rotation_rot47',
        keywords: ['rotation.rot47.keywords'],
      ),
    ],
    [FieldSpec('input', 'rotation.input', TextFieldKind(multiline: true))],
  ),
  keywords: ['rotation.keywords'],
);
