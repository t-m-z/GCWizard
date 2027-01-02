/// BCD-Codes: Metadaten einer Familie (TOOL-013). Jede Ziffer wird für sich mit
/// Nullen und Einsen geschrieben; die Mitglieder unterscheiden sich nur in der
/// Tabelle.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bcdDefinition = ToolDefinition(
  id: 'bcd',
  aliases: [
    ToolAlias('BCDOriginal_bcd_original', {'member': 'original'}),
    ToolAlias('BCDAiken_bcd_aiken', {'member': 'aiken'}),
    ToolAlias('BCDGlixon_bcd_glixon', {'member': 'glixon'}),
    ToolAlias('BCDGray_bcd_gray', {'member': 'gray'}),
    ToolAlias('BCDGrayExcess_bcd_grayexcess', {'member': 'grayexcess'}),
    ToolAlias('BCDLibawCraig_bcd_libawcraig', {'member': 'libawcraig'}),
    ToolAlias('BCDOBrien_bcd_obrien', {'member': 'obrien'}),
    ToolAlias('BCDPetherick_bcd_petherick', {'member': 'petherick'}),
    ToolAlias('BCDStibitz_bcd_stibitz', {'member': 'stibitz'}),
    ToolAlias('BCDTompkins_bcd_tompkins', {'member': 'tompkins'}),
    ToolAlias('BCDHamming_bcd_hamming', {'member': 'hamming'}),
    ToolAlias('BCDBiquinary_bcd_biquinary', {'member': 'biquinary'}),
    ToolAlias('bcd_1of10', {'member': 'one_of_ten'}),
    ToolAlias('BCD1of10_bcd_1of10', {'member': 'one_of_ten'}),
    ToolAlias('bcd_2of5', {'member': 'two_of_five'}),
    ToolAlias('BCD2of5_bcd_2of5', {'member': 'two_of_five'}),
    ToolAlias('bcd_2of5planet', {'member': 'two_of_five_planet'}),
    ToolAlias('BCD2of5Planet_bcd_2of5planet', {'member': 'two_of_five_planet'}),
    ToolAlias('bcd_2of5postnet', {'member': 'two_of_five_postnet'}),
    ToolAlias('BCD2of5Postnet_bcd_2of5postnet', {
      'member': 'two_of_five_postnet',
    }),
  ],
  titleKey: 'tool.bcd',
  descriptionKey: 'bcd.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.bits,
  body: FamilyBody(
    [
      Choice(
        'original',
        'member.bcd_original',
        descriptionKey: 'member.bcd_original.description',
        exampleKey: 'member.bcd_original.example',
      ),
      Choice(
        'aiken',
        'member.bcd_aiken',
        descriptionKey: 'member.bcd_aiken.description',
        exampleKey: 'member.bcd_aiken.example',
      ),
      Choice(
        'glixon',
        'member.bcd_glixon',
        descriptionKey: 'member.bcd_glixon.description',
        exampleKey: 'member.bcd_glixon.example',
      ),
      Choice(
        'gray',
        'member.bcd_gray',
        descriptionKey: 'member.bcd_gray.description',
        exampleKey: 'member.bcd_gray.example',
      ),
      Choice(
        'grayexcess',
        'member.bcd_grayexcess',
        descriptionKey: 'member.bcd_grayexcess.description',
        exampleKey: 'member.bcd_grayexcess.example',
      ),
      Choice(
        'libawcraig',
        'member.bcd_libawcraig',
        descriptionKey: 'member.bcd_libawcraig.description',
        exampleKey: 'member.bcd_libawcraig.example',
      ),
      Choice(
        'obrien',
        'member.bcd_obrien',
        descriptionKey: 'member.bcd_obrien.description',
        exampleKey: 'member.bcd_obrien.example',
      ),
      Choice(
        'petherick',
        'member.bcd_petherick',
        descriptionKey: 'member.bcd_petherick.description',
        exampleKey: 'member.bcd_petherick.example',
      ),
      Choice(
        'stibitz',
        'member.bcd_stibitz',
        descriptionKey: 'member.bcd_stibitz.description',
        exampleKey: 'member.bcd_stibitz.example',
      ),
      Choice(
        'tompkins',
        'member.bcd_tompkins',
        descriptionKey: 'member.bcd_tompkins.description',
        exampleKey: 'member.bcd_tompkins.example',
      ),
      Choice(
        'hamming',
        'member.bcd_hamming',
        descriptionKey: 'member.bcd_hamming.description',
        exampleKey: 'member.bcd_hamming.example',
      ),
      Choice(
        'biquinary',
        'member.bcd_biquinary',
        descriptionKey: 'member.bcd_biquinary.description',
        exampleKey: 'member.bcd_biquinary.example',
        keywords: ['bcd.biquinary.keywords'],
      ),
      Choice(
        'one_of_ten',
        'member.bcd_one_of_ten',
        descriptionKey: 'member.bcd_one_of_ten.description',
        exampleKey: 'member.bcd_one_of_ten.example',
        keywords: ['bcd.one_of_ten.keywords'],
      ),
      Choice(
        'two_of_five',
        'member.bcd_two_of_five',
        descriptionKey: 'member.bcd_two_of_five.description',
        exampleKey: 'member.bcd_two_of_five.example',
        keywords: ['bcd.two_of_five.keywords'],
      ),
      Choice(
        'two_of_five_planet',
        'member.bcd_two_of_five_planet',
        descriptionKey: 'member.bcd_two_of_five_planet.description',
        exampleKey: 'member.bcd_two_of_five_planet.example',
        keywords: ['bcd.two_of_five_planet.keywords'],
      ),
      Choice(
        'two_of_five_postnet',
        'member.bcd_two_of_five_postnet',
        descriptionKey: 'member.bcd_two_of_five_postnet.description',
        exampleKey: 'member.bcd_two_of_five_postnet.example',
        keywords: ['bcd.two_of_five_postnet.keywords'],
      ),
    ],
    [FieldSpec('input', 'bcd.input', TextFieldKind(multiline: true))],
  ),
  keywords: ['bcd.keywords'],
);
