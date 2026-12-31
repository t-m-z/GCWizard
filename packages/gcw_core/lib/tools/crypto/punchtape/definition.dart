/// Lochstreifen der Fernschreiber: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const punchtapeBinary = 'binary', punchtapeDecimal = 'decimal';

const punchtapeDefinition = ToolDefinition(
  id: 'punchtape',
  aliases: [ToolAlias('TeletypewriterPunchTape_punchtape')],
  titleKey: 'tool.punchtape',
  descriptionKey: 'punchtape.description',
  exampleKey: 'punchtape.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'code',
      'punchtape.code',
      ChoiceFieldKind([
        Choice('baudot_1888', 'member.teletypewriter_baudot_1888'),
        Choice('baudot', 'member.teletypewriter_baudot'),
        Choice('murray', 'member.teletypewriter_murray'),
        Choice('siemens', 'member.teletypewriter_siemens'),
        Choice('western_union', 'member.teletypewriter_western_union'),
        Choice('ita1_1926', 'member.teletypewriter_ita1_1926'),
        Choice('ita1_1929', 'member.teletypewriter_ita1_1929'),
        Choice('ita1_eu', 'member.teletypewriter_ita1_eu'),
        Choice('ita1_uk', 'member.teletypewriter_ita1_uk'),
        Choice('ita2_1929', 'member.teletypewriter_ita2_1929'),
        Choice('ita2', 'member.teletypewriter_ita2'),
        Choice('ita2_mtk2', 'member.teletypewriter_ita2_mtk2'),
        Choice('ita2_us_tty', 'member.teletypewriter_ita2_us_tty'),
        Choice('ita3', 'member.teletypewriter_ita3'),
        Choice('ita4', 'member.teletypewriter_ita4'),
        Choice('ia5', 'member.teletypewriter_ia5'),
        Choice('ccir476', 'member.teletypewriter_ccir476'),
        Choice('zc1', 'member.teletypewriter_zc1'),
        Choice('z22', 'member.teletypewriter_z22'),
        Choice('tts', 'member.teletypewriter_tts'),
        Choice('illiac', 'member.teletypewriter_illiac'),
        Choice('algol', 'member.teletypewriter_algol'),
      ]),
      defaultValue: 'baudot_1888',
    ),
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'mirrored',
      'punchtape.mirrored',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'encode',
    ),
    FieldSpec(
      'base',
      'punchtape.base',
      ChoiceFieldKind([
        Choice(punchtapeBinary, 'punchtape.binary'),
        Choice(punchtapeDecimal, 'punchtape.decimal'),
      ]),
      defaultValue: punchtapeBinary,
      mode: 'decode',
    ),
    FieldSpec('tape', 'punchtape.tape', DisplayFieldKind(), mode: 'decode'),
    FieldSpec(
      'figures',
      'punchtape.figures',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'decode',
    ),
  ]),
  keywords: ['punchtape.keywords'],
);
