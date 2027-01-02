/// Fernschreiber: Metadaten einer Familie (TOOL-013). Die Mitglieder
/// unterscheiden sich nur in der Codetabelle. Alte Tools mit eigener Auswahl
/// führen zu dem Eintrag, den sie zuerst zeigten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const teletypewriterDecimal = 'decimal', teletypewriterBinary = 'binary';

const teletypewriterDefinition = ToolDefinition(
  id: 'teletypewriter',
  aliases: [
    ToolAlias('ccitt', {'member': 'ita1_1929'}),
    ToolAlias('CCITTTeletypewriter_ccitt', {'member': 'ita1_1929'}),
    ToolAlias('ccitt_1', {'member': 'ita1_1929'}),
    ToolAlias('CCITT1_ccitt_1', {'member': 'ita1_1929'}),
    ToolAlias('ccitt_2', {'member': 'ita2'}),
    ToolAlias('CCITT2_ccitt_2', {'member': 'ita2'}),
    ToolAlias('ccitt_3', {'member': 'ita3'}),
    ToolAlias('CCITT3_ccitt_3', {'member': 'ita3'}),
    ToolAlias('ccitt_4', {'member': 'ita4'}),
    ToolAlias('CCITT4_ccitt_4', {'member': 'ita4'}),
    ToolAlias('ccitt_5', {'member': 'ia5'}),
    ToolAlias('CCITT5_ccitt_5', {'member': 'ia5'}),
    ToolAlias('ccitt_ancient', {'member': 'baudot_1888'}),
    ToolAlias('AncientTeletypewriter_ccitt_ancient', {'member': 'baudot_1888'}),
    ToolAlias('ccitt_ccir476', {'member': 'ccir476'}),
    ToolAlias('CCIR476_ccitt_ccir476', {'member': 'ccir476'}),
    ToolAlias('ccitt_other', {'member': 'illiac'}),
    ToolAlias('OtherTeletypewriter_ccitt_other', {'member': 'illiac'}),
    ToolAlias('algol', {'member': 'algol'}),
    ToolAlias('ALGOL_algol', {'member': 'algol'}),
    ToolAlias('illiac', {'member': 'illiac'}),
    ToolAlias('ILLIAC_illiac', {'member': 'illiac'}),
    ToolAlias('tts', {'member': 'tts'}),
    ToolAlias('TTS_tts', {'member': 'tts'}),
    ToolAlias('z22', {'member': 'z22'}),
    ToolAlias('Z22_z22', {'member': 'z22'}),
    ToolAlias('zc1', {'member': 'zc1'}),
    ToolAlias('ZC1_zc1', {'member': 'zc1'}),
  ],
  titleKey: 'tool.teletypewriter',
  descriptionKey: 'teletypewriter.description',
  exampleKey: 'teletypewriter.example',
  category: 'science',
  codec: true,
  body: FamilyBody(
    [
      Choice(
        'baudot_1888',
        'member.teletypewriter_baudot_1888',
        descriptionKey: 'member.teletypewriter_baudot_1888.description',
        exampleKey: 'member.teletypewriter_baudot_1888.example',
      ),
      Choice(
        'baudot',
        'member.teletypewriter_baudot',
        descriptionKey: 'member.teletypewriter_baudot.description',
        exampleKey: 'member.teletypewriter_baudot.example',
      ),
      Choice(
        'murray',
        'member.teletypewriter_murray',
        descriptionKey: 'member.teletypewriter_murray.description',
        exampleKey: 'member.teletypewriter_murray.example',
      ),
      Choice(
        'siemens',
        'member.teletypewriter_siemens',
        descriptionKey: 'member.teletypewriter_siemens.description',
        exampleKey: 'member.teletypewriter_siemens.example',
      ),
      Choice(
        'western_union',
        'member.teletypewriter_western_union',
        descriptionKey: 'member.teletypewriter_western_union.description',
        exampleKey: 'member.teletypewriter_western_union.example',
      ),
      Choice(
        'ita1_1926',
        'member.teletypewriter_ita1_1926',
        descriptionKey: 'member.teletypewriter_ita1_1926.description',
        exampleKey: 'member.teletypewriter_ita1_1926.example',
      ),
      Choice(
        'ita1_1929',
        'member.teletypewriter_ita1_1929',
        descriptionKey: 'member.teletypewriter_ita1_1929.description',
        exampleKey: 'member.teletypewriter_ita1_1929.example',
      ),
      Choice(
        'ita1_eu',
        'member.teletypewriter_ita1_eu',
        descriptionKey: 'member.teletypewriter_ita1_eu.description',
        exampleKey: 'member.teletypewriter_ita1_eu.example',
      ),
      Choice(
        'ita1_uk',
        'member.teletypewriter_ita1_uk',
        descriptionKey: 'member.teletypewriter_ita1_uk.description',
        exampleKey: 'member.teletypewriter_ita1_uk.example',
      ),
      Choice(
        'ita2_1929',
        'member.teletypewriter_ita2_1929',
        descriptionKey: 'member.teletypewriter_ita2_1929.description',
        exampleKey: 'member.teletypewriter_ita2_1929.example',
      ),
      Choice(
        'ita2',
        'member.teletypewriter_ita2',
        descriptionKey: 'member.teletypewriter_ita2.description',
        exampleKey: 'member.teletypewriter_ita2.example',
      ),
      Choice(
        'ita2_mtk2',
        'member.teletypewriter_ita2_mtk2',
        descriptionKey: 'member.teletypewriter_ita2_mtk2.description',
        exampleKey: 'member.teletypewriter_ita2_mtk2.example',
      ),
      Choice(
        'ita2_us_tty',
        'member.teletypewriter_ita2_us_tty',
        descriptionKey: 'member.teletypewriter_ita2_us_tty.description',
        exampleKey: 'member.teletypewriter_ita2_us_tty.example',
      ),
      Choice(
        'ita3',
        'member.teletypewriter_ita3',
        descriptionKey: 'member.teletypewriter_ita3.description',
        exampleKey: 'member.teletypewriter_ita3.example',
      ),
      Choice(
        'ita4',
        'member.teletypewriter_ita4',
        descriptionKey: 'member.teletypewriter_ita4.description',
        exampleKey: 'member.teletypewriter_ita4.example',
      ),
      Choice(
        'ia5',
        'member.teletypewriter_ia5',
        descriptionKey: 'member.teletypewriter_ia5.description',
        exampleKey: 'member.teletypewriter_ia5.example',
      ),
      Choice(
        'ccir476',
        'member.teletypewriter_ccir476',
        descriptionKey: 'member.teletypewriter_ccir476.description',
        exampleKey: 'member.teletypewriter_ccir476.example',
      ),
      Choice(
        'zc1',
        'member.teletypewriter_zc1',
        descriptionKey: 'member.teletypewriter_zc1.description',
        exampleKey: 'member.teletypewriter_zc1.example',
      ),
      Choice(
        'z22',
        'member.teletypewriter_z22',
        descriptionKey: 'member.teletypewriter_z22.description',
        exampleKey: 'member.teletypewriter_z22.example',
      ),
      Choice(
        'tts',
        'member.teletypewriter_tts',
        descriptionKey: 'member.teletypewriter_tts.description',
        exampleKey: 'member.teletypewriter_tts.example',
      ),
      Choice(
        'illiac',
        'member.teletypewriter_illiac',
        descriptionKey: 'member.teletypewriter_illiac.description',
        exampleKey: 'member.teletypewriter_illiac.example',
      ),
      Choice(
        'algol',
        'member.teletypewriter_algol',
        descriptionKey: 'member.teletypewriter_algol.description',
        exampleKey: 'member.teletypewriter_algol.example',
      ),
    ],
    [
      FieldSpec(
        'input',
        'teletypewriter.input',
        TextFieldKind(multiline: true),
      ),
      FieldSpec(
        'base',
        'teletypewriter.base',
        ChoiceFieldKind([
          Choice(teletypewriterDecimal, 'teletypewriter.decimal'),
          Choice(teletypewriterBinary, 'teletypewriter.binary'),
        ]),
        defaultValue: teletypewriterDecimal,
      ),
    ],
  ),
  keywords: ['teletypewriter.keywords'],
);
