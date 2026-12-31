/// Spiel des Lebens: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gameOfLifeDefinition = ToolDefinition(
  id: 'gameoflife',
  aliases: [ToolAlias('GameOfLife_gameoflife')],
  titleKey: 'tool.gameoflife',
  descriptionKey: 'gameoflife.description',
  category: 'games',
  codec: true,
  codecLabels: CodecLabels.simulate,
  body: FormBody([
    FieldSpec('input', 'gameoflife.input', TextFieldKind(), mode: 'encode'),
    FieldSpec(
      'file',
      'gameoflife.file',
      FileFieldKind(
        extensions: ['rle', 'cells', 'txt'],
        maxBytes: 5000000,
        optional: true,
      ),
      mode: 'decode',
    ),
    FieldSpec('board', 'gameoflife.board', BoardFieldKind(), mode: 'decode'),
    FieldSpec(
      'width',
      'gameoflife.width',
      IntegerFieldKind(min: 2, max: 2000),
      defaultValue: 12,
      mode: 'decode',
    ),
    FieldSpec(
      'height',
      'gameoflife.height',
      IntegerFieldKind(min: 2, max: 2000),
      defaultValue: 12,
      mode: 'decode',
    ),
    FieldSpec(
      'steps',
      'gameoflife.steps',
      IntegerFieldKind(min: 0, max: 100000),
      defaultValue: 1,
      mode: 'decode',
    ),
    FieldSpec(
      'rules',
      'gameoflife.rules',
      ChoiceFieldKind([
        Choice('auto', 'gameoflife.auto'),
        Choice('conway', 'gameoflife.conway'),
        Choice('copy', 'gameoflife.copy'),
        Choice('s3_b3', 'gameoflife.s3_b3'),
        Choice('s13_b3', 'gameoflife.s13_b3'),
        Choice('s34_b3', 'gameoflife.s34_b3'),
        Choice('s35_b3', 'gameoflife.s35_b3'),
        Choice('s2_b3', 'gameoflife.s2_b3'),
        Choice('s24_b3', 'gameoflife.s24_b3'),
        Choice('s245_b3', 'gameoflife.s245_b3'),
        Choice('s125_b36', 'gameoflife.s125_b36'),
        Choice('inverse_conway', 'gameoflife.inverse_conway'),
        Choice('inverse_copy', 'gameoflife.inverse_copy'),
        Choice('custom', 'gameoflife.custom'),
        Choice('inverse_custom', 'gameoflife.inverse_custom'),
      ]),
      defaultValue: 'auto',
      mode: 'decode',
    ),
    FieldSpec(
      'survive',
      'gameoflife.survive',
      TextFieldKind(),
      defaultValue: '23',
      mode: 'decode',
      when: ShowWhen('rules', {'custom', 'inverse_custom'}),
    ),
    FieldSpec(
      'birth',
      'gameoflife.birth',
      TextFieldKind(),
      defaultValue: '3',
      mode: 'decode',
      when: ShowWhen('rules', {'custom', 'inverse_custom'}),
    ),
    FieldSpec(
      'edge',
      'gameoflife.edge',
      ChoiceFieldKind([
        Choice('auto', 'gameoflife.edge_auto'),
        Choice('dead', 'gameoflife.edge_dead'),
        Choice('round', 'gameoflife.edge_round'),
      ]),
      defaultValue: 'auto',
      mode: 'decode',
    ),
  ]),
  licenses: [
    ToolLicensePortedCode(
      author: 'Thomas L. Robinson',
      title: 'Game of Life pattern generator and tools',
      sourceUrl: 'https://web.archive.org/web/20261017123201/https://github.com/tlrobinson/life-gen/',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20261017123440/https://github.com/tlrobinson/life-gen/commit/005f5cca4a10ab5884983755ddafab2617a90188',
    ),
  ],
  keywords: ['gameoflife.keywords'],
);
